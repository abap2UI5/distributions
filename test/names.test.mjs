import { test } from "node:test";
import assert from "node:assert/strict";
import { existsSync, readFileSync } from "node:fs";
import { COMPONENTS, VARIANTS, branchOf, deriveNames, installNamespace, matrix, stageDir } from "../build.mjs";

test("a customer name", () => {
  const n = deriveNames("ZABAP2UI5");
  assert.equal(n.prefix, "zabap2ui5_");
  assert.equal(n.input, "zabap2ui5");
  assert.equal(n.bsp, "ZABAP2UI5");
  assert.equal(n.service, "ZABAP2UI5");
  assert.equal(n.endpoint, "/sap/bc/zabap2ui5");
  assert.equal(branchOf(n, "standard"), "zabap2ui5-standard");
  assert.equal(branchOf(n, "cloud"), "zabap2ui5-cloud");
});

test("a registered namespace, in every spelling", () => {
  for (const input of ["/kro/", "/KRO/", "#kro#"]) {
    const n = deriveNames(input);
    assert.equal(n.prefix, "/kro/");
    assert.equal(n.input, "/kro/");
    assert.equal(n.bsp, "/KRO/UI5");
    assert.equal(n.service, "/KRO/UI5");
    assert.equal(n.endpoint, "/sap/bc/kro/ui5");
    assert.deepEqual(n.namespaceNodes, ["/sap/bc/kro", "/sap/bc/ui5_ui5/kro", "/sap/bc/bsp/kro"]);
    assert.equal(branchOf(n, "standard"), "#kro#-standard");
  }
});

test("the namespace /Z2UI5/ is a name of its own", () => {
  const n = deriveNames("#z2ui5#");
  assert.equal(n.prefix, "/z2ui5/");
  assert.equal(branchOf(n, "cloud"), "#z2ui5#-cloud");
});

test("refused names", () => {
  assert.throws(() => deriveNames("z2ui5"), /original name/);
  assert.throws(() => deriveNames("zabap2ui5zz"), /at most 10/);
  assert.throws(() => deriveNames("/abap2ui5x/"), /at most 10/);
  assert.throws(() => deriveNames("zmyui5_"), /ends in/);
  assert.throws(() => deriveNames("/abap2ui5"), /neither/);
  assert.throws(() => deriveNames("2abap"), /neither/);
  assert.throws(() => deriveNames(""), /needed/);
});

test("the deliveries: every name in every variant, one branch each", () => {
  const m = matrix({ names: ["zabap2ui5", "/kro/"], variants: ["standard", "cloud"] });
  assert.deepEqual(m.map((d) => d.branch), ["zabap2ui5-standard", "zabap2ui5-cloud", "#kro#-standard", "#kro#-cloud"]);
  assert.throws(() => matrix({ names: ["zabap2ui5"], variants: ["onprem"] }), /unknown variant/);
});

test("deliveries.json holds valid names and no branch twice", () => {
  const m = matrix(JSON.parse(readFileSync(new URL("../deliveries.json", import.meta.url), "utf8")));
  assert.equal(new Set(m.map((d) => d.branch)).size, m.length);
});

test("the components: one folder each, a branch for every variant", () => {
  assert.deepEqual(COMPONENTS.map((c) => c.id), ["abap2UI5", "custom-controls", "ui-toolkit", "system-cockpit"]);
  assert.deepEqual(COMPONENTS.map((c) => c.folder), ["01", "02", "03", "04"]);
  for (const c of COMPONENTS) assert.deepEqual(Object.keys(c.branch), Object.keys(VARIANTS));
});

// abaplint renames an HTTP service by replacing the old name in the whole
// path of its file: a staging folder that contains "z2ui5" sends the file
// outside the output (#z2ui5#-cloud lost its HTTP service that way)
test("no staging folder contains the original name", () => {
  const names = JSON.parse(readFileSync(new URL("../deliveries.json", import.meta.url), "utf8")).names;
  const dirs = new Set();
  for (const name of names) {
    for (const variant of Object.keys(VARIANTS)) {
      const dir = stageDir(deriveNames(name), variant);
      assert.doesNotMatch(dir, /z2ui5/i);
      dirs.add(dir);
    }
  }
  assert.equal(dirs.size, names.length * Object.keys(VARIANTS).length);
});

// the first install step of a branch README: a namespace published with its
// repair license is entered as recipient, one without needs the owner's
// developer license; a developer license is never published
test("the install step of a namespace", () => {
  const reg = { "/z2ui5/": { text: "abap2UI5", owner: "https://github.com/abap2UI5", repairLicense: "22919708320202455884" } };
  const std = installNamespace(deriveNames("/z2ui5/"), "standard", reg);
  assert.match(std, /\| Role \| `C` \(recipient\) \|/);
  assert.match(std, /\| Repair license \| `22919708320202455884` \|/);
  assert.match(std, /System Change Option/);
  const cloud = installNamespace(deriveNames("/z2ui5/"), "cloud", reg);
  assert.match(cloud, /Maintain Namespaces/);
  assert.doesNotMatch(cloud, /SE03/);
  assert.match(installNamespace(deriveNames("/kro/"), "standard", reg), /with a developer license/);
  assert.equal(installNamespace(deriveNames("zabap2ui5"), "standard", reg), "1. Create a package to pull into.\n");
  assert.throws(() => installNamespace(deriveNames("/z2ui5/"), "standard", { "/z2ui5/": { ...reg["/z2ui5/"], developerLicense: "1" } }), /no developer license/);
  assert.throws(() => installNamespace(deriveNames("/z2ui5/"), "standard", { "/z2ui5/": { ...reg["/z2ui5/"], repairLicense: "123" } }), /20-digit/);
});

test("deliveries.json registers only namespaces it delivers", () => {
  const d = JSON.parse(readFileSync(new URL("../deliveries.json", import.meta.url), "utf8"));
  for (const [name, reg] of Object.entries(d.namespaces ?? {})) {
    assert.ok(d.names.includes(name), `${name} is not delivered`);
    for (const variant of d.variants) installNamespace(deriveNames(name), variant, d.namespaces);
    assert.deepEqual(Object.keys(reg).sort(), ["owner", "repairLicense", "text"]);
  }
});

// abapGit offers main by default; its .abapgit.xml points at a folder that
// does not exist, so a pull of main finds no object - the original z2ui5_*
// sources under src/ would collide with an installed abap2UI5
test("main cannot be pulled with abapGit", () => {
  const xml = readFileSync(new URL("../.abapgit.xml", import.meta.url), "utf8");
  const folder = xml.match(/<STARTING_FOLDER>(.*)<\/STARTING_FOLDER>/)?.[1];
  assert.equal(folder, "/pull-a-delivery-branch-not-main/");
  assert.equal(existsSync(new URL(`..${folder}`, import.meta.url)), false);
});
