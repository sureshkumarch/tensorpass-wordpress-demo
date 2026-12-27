# WordPress AI Knowledge Assistant

An independent, local demonstration of the TensorPass AI Connect WordPress integration, developed and evaluated by Suresh Kumar CH ([sureshkumarch](https://github.com/sureshkumarch)).

The assistant answers questions about a fictional WordPress knowledge base, combines relevant pages and links to its sources. The project demonstrates integration, troubleshooting and repeatable API validation rather than changes to the upstream SDK.

## Source and environment

- Upstream: [tensorpass/aiconnect](https://github.com/tensorpass/aiconnect)
- Fork: [sureshkumarch/aiconnect](https://github.com/sureshkumarch/aiconnect)
- Tested source commit: [f45c26b18851b5b1c964292af4ea6dba6c3e4baa](https://github.com/tensorpass/aiconnect/commit/f45c26b18851b5b1c964292af4ea6dba6c3e4baa)
- WordPress AI Connect plugin: 0.2.1
- Windows / XAMPP / PHP 8.1.25 / Apache 2.4.58 / MariaDB
- Local site: `https://tensorpass.local/ai-assistant/` (not publicly accessible)
- Gutenberg AI Connect Chat block, OpenRouter OAuth and MCP

The SDK repository had a clean tracked working tree at the time of verification. Upstream SDK code and its licensing remain with the upstream project.

## Demonstration

![An answer combining services and support policy](screenshots/06_Multi_Page_Retrieval_Pass.png)

![A response acknowledging unpublished pricing information](screenshots/07_Unavailable_Information_Pass.png)

## Validation

Testing was completed on 27 December 2026 in the
local WordPress development environment.

| Validation Category | Passed | Total |
|---|---:|---:|
| Chatbot functional testing | 7 | 7 |
| Chatbot content protection | 2 | 2 |
| Direct MCP API integration | 3 | 3 |
| Direct MCP content protection | 2 | 2 |
| Manual test cases | 14 | 14 |
| Automated MCP API retests | 5 | 5 |

All 14 planned manual test cases passed. The five direct MCP test cases (TC-10 to TC-14) were subsequently repeated using the reusable PowerShell validation script, with all five passing.

The automated validation covers:

- MCP tool discovery (tools/list)
- WordPress content search (search_posts)
- Published content retrieval (get_post)
- Draft content protection
- Private content protection

![Automated MCP validation results](screenshots/15_MCP_Automated_Validation_Pass.png)

See the [detailed test report](docs/TEST-REPORT.md).

These results demonstrate the expected behavior for the tested scenarios and do not constitute a comprehensive security audit.

## Reproduce the demo

1. Follow [installation](docs/INSTALLATION.md).
2. Create the pages in [example knowledge base](examples/knowledge-base.md).
3. Read the [architecture](docs/ARCHITECTURE.md) and [test report](docs/TEST-REPORT.md).
4. Run the validation script on the local site as documented in the installation guide.
5. Consult [troubleshooting](docs/TROUBLESHOOTING.md) if needed.

## Scope and attribution

This is an independent demonstration, not an official TensorPass website or an upstream pull request. Services, support policies and restricted test references are fictional. No credentials, database dump, private certificates or generated SDK bundles belong in this repository. The local website requires your own WordPress installation and provider account.
