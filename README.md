# distributions

| Name | Objects | Standard | Cloud |
|---|---|---|---|
| `ZABAP2UI5` | `zabap2ui5_cl_ui5_` | [`zabap2ui5-standard`](https://github.com/abap2UI5/distributions/tree/zabap2ui5-standard) | [`zabap2ui5-cloud`](https://github.com/abap2UI5/distributions/tree/zabap2ui5-cloud) |
| `/Z2UI5/` | `/z2ui5/cl_ui5_` | [`#z2ui5#-standard`](https://github.com/abap2UI5/distributions/tree/%23z2ui5%23-standard) | [`#z2ui5#-cloud`](https://github.com/abap2UI5/distributions/tree/%23z2ui5%23-cloud) |
| `/KRO/` | `/kro/cl_ui5_` | [`#kro#-standard`](https://github.com/abap2UI5/distributions/tree/%23kro%23-standard) | [`#kro#-cloud`](https://github.com/abap2UI5/distributions/tree/%23kro%23-cloud) |
| `/CA2UI5/` | `/ca2ui5/cl_ui5_` | [`#ca2ui5#-standard`](https://github.com/abap2UI5/distributions/tree/%23ca2ui5%23-standard) | [`#ca2ui5#-cloud`](https://github.com/abap2UI5/distributions/tree/%23ca2ui5%23-cloud) |

**Pull a delivery branch, never `main`.** abapGit offers `main` by default, but
it holds the original sources under their `z2ui5_*` names, `src/standard` and
`src/cloud` side by side - in a system with abap2UI5 every object of it
"already exists outside of the package hierarchy". Choose the branch in the
table above in abapGit's New Online. The package to pull into has at most 21
characters: the deepest package below it appends `_01_00_01`.
So that a pull of `main` cannot happen by mistake, the `.abapgit.xml` of
`main` points abapGit at the folder `/pull-a-delivery-branch-not-main/`,
which does not exist: abapGit finds no object on `main` and pulls nothing.

**Not listed here? Want a distribution of your own?** Add your name to
[`deliveries.json`](deliveries.json) and send a pull request - or fork this
repository and run it yourself.

## What is included

[abap2UI5](https://github.com/abap2UI5/abap2UI5) and its addons in two delivery
variants on `main`, and from them **renamed installations** on delivery branches - each
one an abapGit repository to pull, for a parallel installation next to an
existing abap2UI5 or for a system that installs everything under a registered
namespace.

Every delivery holds the framework and three addons, all under the one name:

| Folder | Component | Repository |
|---|---|---|
| `src/01` | abap2UI5 - the framework | [abap2UI5/abap2UI5](https://github.com/abap2UI5/abap2UI5) |
| `src/02` | custom-controls | [abap2UI5-addons/custom-controls](https://github.com/abap2UI5-addons/custom-controls) |
| `src/03` | ui-toolkit | [abap2UI5-addons/ui-toolkit](https://github.com/abap2UI5-addons/ui-toolkit) |
| `src/04` | system-cockpit | [abap2UI5-addons/app-system-cockpit](https://github.com/abap2UI5-addons/app-system-cockpit) |

## main

| Folder | For | Sources |
|---|---|---|
| `src/standard` | every Standard ABAP system from 7.02 | the branch `702` of each repository - the downported sources |
| `src/cloud` | ABAP Cloud | abap2UI5's branch `cloud`, `main` of the addons |

Below each, the four folders above (`01` .. `04`), holding `src/` of that
repository. A delivery needs no new syntax, so the downported sources are the
standard ones: one code line for every on-premise release.

Nothing in `src/`, `upstream/` or `notices/` is edited here - `node build.mjs sync`
replaces it, and `sources.json` names the commits it was taken from.
`notices/<variant>/<folder>` holds `LICENSE` and `LICENSES-THIRD-PARTY.txt` of
each component, as its repository has them.
`upstream/` is what a rename needs of abap2UI5's own tooling (its rename
config, `rename-literal-gate`, `tools/bsp_rename`).

Each folder has its own two lint configurations, pointing at that folder only:

| Folder | abaplint | abap2UI5-linter |
|---|---|---|
| `src/standard` | `abaplint.jsonc` (v702) | `abap2ui5lint.standard.jsonc` |
| `src/cloud` | `abaplint.cloud.jsonc` (Cloud) | `abap2ui5lint.cloud.jsonc` |

`abaplint.jsonc` sits at the root, so it is the configuration abaplint.app
reads; without one the app checks all of `main` with every default rule.
`src/cloud` is checked by the workflow.

```bash
npm ci
npm run lint            # both, or lint:standard / lint:cloud
npm test
```

## How a delivery is built

`deliveries.json` lists the names and the variants; every name is built in
every variant, on the branch `<name>-<variant>` (`#` for the `/` of a
namespace, as abapGit writes it).

A branch holds `.abapgit.xml`, `LICENSE`, `LICENSES-THIRD-PARTY.txt`, a
`README.md` with the install steps, `src/` and the `abaplint.jsonc` it is
checked with; the outcome is the badge of its README. `LICENSE` is abap2UI5's;
`LICENSES-THIRD-PARTY.txt` is put together from `notices/` - the licence of
every addon and the notices of the work of others in the sources.

```bash
node build.mjs deliver zabap2ui5 standard     # src/standard -> out/zabap2ui5-standard
node build.mjs deliver /kro/ cloud            # src/cloud    -> out/#kro#-cloud
```

What a delivery is made of:

1. The framework (`src/00`..`src/02` of abap2UI5) and the addons, in one run:
   `abaplint --rename` with abap2UI5's rename config turns every `z2ui5_*`
   class, interface and table into `<prefix>*` and rewrites every reference,
   also those from an addon into the framework. abap2UI5's
   `rename-literal-gate` proves no string literal of the framework still
   names an object by its old name, the same check runs over the addons, and
   the length of every renamed object is checked. Two kinds of literal are
   rewritten here: in the test classes every literal naming a renamed object,
   and in the start app every class name (config class and sample apps are
   expected under the same prefix).
2. `src/03` of abap2UI5, the service package:
   - **standard**: abap2UI5's `tools/bsp_rename` - the ICF node becomes
     `/sap/bc/<name>` (`/sap/bc/<ns>/ui5` for a namespace, with its namespace
     node), and the handler calls the renamed framework. The branch `702`
     comes without the launchpad BSP, and so does a standard delivery.
   - **cloud**: the HTTP service becomes `<NAME>` (`/NS/UI5`), with its
     inbound service, communication scenario and handler - renamed in the
     same `abaplint --rename` as step 1, by abaplint's renamers of HTTP, SCO2
     and SIA6 (from `@abaplint/cli` 2.120.124), and checked here. Not carried: the
     SUSH of the HTTP service (its object name is a hash the system derives,
     the system creates it with the service) and the launchpad integration
     (IAM app, business catalog), which names that hash and the deployed
     Fiori app of the original.
3. abaplint over the result, with the configuration of its variant.

Rules for a name are abap2UI5's: a customer name has at most 10 characters, a
registered namespace at most 10 with both slashes. A namespace has to exist in
the target system (SE03) before the pull.

`/Z2UI5/` is the registered namespace of abap2UI5. Its owner publishes the
repair license, so a system takes it as recipient - the install steps of the
`#z2ui5#` branches list the values:

| Field | Value |
|---|---|
| Namespace | `/Z2UI5/` |
| Role | `C` (recipient) |
| Repair license | `22919708320202455884` |
| Short text | abap2UI5 is a framework for developing UI5 apps in ABAP |
| Owner | https://github.com/abap2UI5 |

On Standard ABAP, set it to modifiable afterwards (SE03, System Change
Option). A namespace is given these values in `deliveries.json`
(`namespaces`: `text`, `owner`, `repairLicense`) - the repair license only,
never the developer license; a namespace without an entry is installed with
the owner's developer license.

`/Z2UI5/` is not a neighbour of the original: its namespace node
`/sap/bc/z2ui5` is the ICF node the original abap2UI5 serves its handler from.
Install one or the other in a system.

## Workflow

[`build`](.github/workflows/build.yaml) runs daily, on a push to `main` and by
hand: it syncs `main` from the four repositories, lints the two folders and pushes every
delivery branch - as one commit on top of the commit of `main` it was built
from, replacing the previous one, so a delivery branch is always one commit
ahead of `main` and none behind. On a pull request it lints and builds, and pushes
nothing. The jobs that run npm hold a read-only token; what they built goes as
an artifact to the two jobs that push (`push-sources`, `publish`), which run
git only. To add a delivery, add its name to `deliveries.json`.

## License

MIT - see [LICENSE](LICENSE). The sources are those of abap2UI5 and its addons,
each under the MIT License; they carry the work of others
([ajson](https://github.com/sbcgua/ajson),
[S-RTTI](https://github.com/sandraros/S-RTTI), the utility classes of
[abap-util](https://github.com/abap-util/technical-api), the frontend libraries
of custom-controls), whose notices and licences are in `notices/` on `main` and
in `LICENSES-THIRD-PARTY.txt` of every delivery.
