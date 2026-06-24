import { $ } from "bun"
import os from "node:os"

let factorioArgsSeparator = process.argv.indexOf("--")
if (factorioArgsSeparator === -1) { factorioArgsSeparator = process.argv.length }
const args = process.argv.slice(2, factorioArgsSeparator)
const factorioArgs = process.argv.slice(factorioArgsSeparator + 1)
const positionalArgs = args.filter(v => !v.startsWith("--"))

const ownMods = args.includes("--own-mods")
const experimental = args.includes("--experimental")
const instanceName = positionalArgs[positionalArgs.length - 1]
if (!instanceName) {
    throw "Missing instance name. Usage:\nbun run.sh.js [--own-mods] [--experimental] <instance-name> -- [--fullscreen=false] [...other factorio opts]"
}

const home = os.homedir()
const executable = experimental
    ? `${home}/Downloads/Factorio_2.1.7/bin/x64/factorio.exe`
    : `${home}/Downloads/Factorio_2.0.76/bin/x64/factorio.exe`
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
