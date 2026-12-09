# License boundaries (owner review required)

New files are a proposed project contribution; the owner must select their
license before public release. No upstream proprietary files are included.
Upstream `stdlib/smack/` is Apache-2.0; preserve notices when reusing it.
Upstream `ecosystem/smackui/` is under the Karpl Proprietary License; do not
copy into a public SDK or silently relicense it. The external socam tool is
AGPL-3.0 and upstream `tools/socam_bridge.ks` requires subprocess-only use.
Do not embed, link, derive from, or package that binary in mobile artifacts.
Do not assume that a subprocess is permitted on iOS; keep external socam as
optional desktop/CI tooling only. Review platform and third-party licenses.
