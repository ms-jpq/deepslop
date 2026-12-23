#!/usr/bin/env -S -- node

import { ok } from "node:assert/strict"
import { readFile } from "node:fs/promises"
import { EOL } from "node:os"
import { dirname, extname, resolve } from "node:path"
import process, { argv, stderr } from "node:process"
import { fileURLToPath, pathToFileURL } from "node:url"

import { fullFormats } from "ajv-formats/dist/formats.js"
import AjvDraft04Module from "ajv-draft-04/dist/index.js"
import { Ajv2019 } from "ajv/dist/2019.js"
import { Ajv2020 } from "ajv/dist/2020.js"
import { Ajv } from "ajv/dist/ajv.js"
import { parseAllDocuments } from "yaml"

type Schema = Record<string, unknown>

const encoding = "utf8"
const AjvDraft04 = AjvDraft04Module.default
const schemaUri = {
  remote: /^https?:\/\//,
  meta: /^https?:\/\/json-schema\.org\/draft\//,
}
const schemaDraft = {
  draft04: /\/draft-04\/schema#?$/,
  draft06: /\/draft-06\/schema#?$/,
  draft07: /\/draft-07\/schema#?$/,
  draft2019: /\/draft\/2019-09\/schema#?$/,
  draft2020: /\/draft\/2020-12\/schema#?$/,
}

const parseDocuments = (path: string, source: string): unknown[] => {
  switch (extname(path)) {
    case ".json":
      return [JSON.parse(source)]
    case ".yaml":
    case ".yml":
      return parseAllDocuments(source, { merge: true }).map((document): unknown => {
        const [error] = document.errors
        if (error) {
          throw error
        }
        return document.toJS()
      })
    default:
      return [{}]
  }
}

const schema = (value: unknown): Schema => {
  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    ok(false)
  }
  return Object.fromEntries(Object.entries(value))
}

const modeline = (source: string): string | undefined => {
  const [first = ""] = source.split(EOL, 1)
  const lsp = /^\s*(?:#|\/\/)?\s*(?:yaml|json)-language-server:\s*\$schema=(\S+)\s*$/.exec(first)
  const taplo = /^\s*#:schema\s+(\S+)\s*$/.exec(first)
  return lsp?.[1] ?? taplo?.[1]
}

const schemaKey = (value: unknown): string | undefined => {
  if (typeof value !== "object" || value === null || Array.isArray(value)) {
    return undefined
  }

  const entry = Object.entries(value).find(([key]: [string, unknown]): boolean => key === "$schema")
  if (entry === undefined) {
    return undefined
  }

  const [, declaration] = entry
  return typeof declaration === "string" ? declaration : undefined
}

const schemaDocument = (uri: string, value: unknown): Schema => ({ ...schema(value), $id: uri })

const parseSchema = (location: URL, source: string): Schema => {
  const documents = parseDocuments(location.pathname, source)
  ok(documents.length === 1, "Expected one schema document")
  return schemaDocument(location.href, documents[0])
}

const canonicalUri = (uri: string): string => {
  const location = new URL(uri)
  location.hash = ""
  return location.href
}

const readSchema = async (uri: string): Promise<Schema> => {
  const location = new URL(uri)
  location.hash = ""

  switch (location.protocol) {
    case "file:": {
      const path = fileURLToPath(location)
      const source = await readFile(path, encoding)
      return parseSchema(location, source)
    }
    case "http:":
    case "https:": {
      const response = await fetch(location)
      if (!response.ok) {
        throw new Error(`Unable to fetch schema: ${location.href} (${response.status} ${response.statusText})`)
      }

      const source = await response.text()
      const resolved = new URL(response.url)
      resolved.hash = ""
      return parseSchema(resolved, source)
    }
    default:
      throw new Error(`Unsupported schema URI: ${location.href}`)
  }
}

const loader = (): ((uri: string) => Promise<Schema>) => {
  const schemas = new Map<string, Promise<Schema>>()

  return async (uri: string): Promise<Schema> => {
    const key = canonicalUri(uri)
    const existing = schemas.get(key)
    if (existing !== undefined) {
      return existing
    }

    const loaded = readSchema(key)
    schemas.set(key, loaded)
    return loaded
  }
}

const schemaLocation = (path: string, declaration: string): string =>
  schemaUri.remote.test(declaration) ? declaration : pathToFileURL(resolve(dirname(path), declaration)).href

const unsupportedSchemaDraft = (declaration: string): never => {
  throw new Error(`Unsupported JSON Schema draft: ${declaration}`)
}

type JsonSchemaValidator = InstanceType<typeof AjvDraft04> | Ajv | Ajv2019 | Ajv2020

const addFormats = <Validator extends JsonSchemaValidator>(ajv: Validator): Validator => {
  for (const [name, format] of Object.entries(fullFormats)) {
    ajv.addFormat(name, format)
  }
  return ajv
}

const ajvFor = (schemaDeclaration: string, loadSchema: (uri: string) => Promise<Schema>): JsonSchemaValidator => {
  const options = { allErrors: true, loadSchema, strict: false }

  switch (true) {
    case schemaDraft.draft04.test(schemaDeclaration):
      return addFormats(new AjvDraft04(options))
    case schemaDraft.draft06.test(schemaDeclaration):
    case schemaDraft.draft07.test(schemaDeclaration):
      return addFormats(new Ajv(options))
    case schemaDraft.draft2019.test(schemaDeclaration):
      return addFormats(new Ajv2019(options))
    case schemaDeclaration === "":
    case schemaDraft.draft2020.test(schemaDeclaration):
      return addFormats(new Ajv2020(options))
    default:
      return unsupportedSchemaDraft(schemaDeclaration)
  }
}

const validate = async (path: string, { source }: { source: string }): Promise<void> => {
  const documents = parseDocuments(path, source)
  const declaration = modeline(source)
  const loadSchema = loader()
  const validators = new Map<string, JsonSchemaValidator>()
  for (const [index, data] of documents.entries()) {
    const schemaDeclaration = declaration ?? schemaKey(data)
    if (schemaDeclaration === undefined) {
      continue
    }

    if (schemaUri.meta.test(schemaDeclaration)) {
      const loaded = schemaDocument(pathToFileURL(path).href, data)
      await ajvFor(schemaKey(loaded) ?? "", loadSchema).compileAsync(loaded)
      continue
    }

    const loaded = await loadSchema(schemaLocation(path, schemaDeclaration))
    const draft = schemaKey(loaded) ?? ""
    const ajv = validators.get(draft) ?? ajvFor(draft, loadSchema)
    validators.set(draft, ajv)
    const validator = await ajv.compileAsync(loaded)
    if (!validator(data)) {
      const prefix = documents.length > 1 ? `Document ${index + 1}: ` : ""
      throw new Error(prefix + ajv.errorsText(validator.errors))
    }
  }
}

const main = async (): Promise<number> => {
  const [, , dataPath] = argv
  ok(dataPath !== undefined)

  try {
    const path = resolve(dataPath)
    const source = await readFile(path, encoding)
    await validate(path, { source })
    return 0
  } catch (error: unknown) {
    const message = error instanceof Error ? error.message : String(error)
    stderr.write(`Invalid: ${dataPath}${EOL}${message}${EOL}`)
    return 1
  }
}

process.exitCode = await main()
