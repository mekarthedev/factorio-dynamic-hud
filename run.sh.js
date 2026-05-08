import { $ } from "bun"
import os from "node:os"

let factorioArgsSeparator = Bun.argv.indexOf("--")
if (factorioArgsSeparator === -1) { factorioArgsSeparator = Bun.argv.length }
const args = Bun.argv.slice(0, factorioArgsSeparator)
const factorioArgs = Bun.argv.slice(factorioArgsSeparator + 1)
const positionalArgs = args.filter(v => !v.startsWith("--"))

const ownMods = args.includes("--own-mods")
const instanceName = positionalArgs[positionalArgs.length - 1]
if (!instanceName) { throw "Missing instance name" }

const home = os.homedir()
const executable = `${home}/Downloads/Factorio_2.0.76/bin/x64/factorio.exe`
const originalWriteDir = `${home}/AppData/Roaming/Factorio`
const writeDir = `${process.cwd()}/.factorio-instances/${instanceName}`
const configFile = `${writeDir}/config/config.ini`

await $`mkdir -p ${writeDir}`
await $`cp ${originalWriteDir}/config/config.ini ${configFile}`
await Bun.write(configFile, (await Bun.file(configFile).text()).replace(/^write-data=.*$/m, `write-data=${writeDir}`))

if (!ownMods) {
    factorioArgs.push(`--mod-directory=${originalWriteDir}/mods`)
}
await $`${executable} --config=${configFile} ${factorioArgs}`
