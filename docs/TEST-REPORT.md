# Manual and Automated Validation Report

Execution date: 27 December 2026. Local Windows XAMPP installation, AI Connect plugin 0.2.1, Chrome/OpenRouter auto. Source commit: `f45c26b18851b5b1c964292af4ea6dba6c3e4baa`.

**Result: 14/14 manual scenarios passed**, as assessed from the operator-supplied screenshots and terminal outputs. There are 16 screenshots (TC-01 and TC-04 each use two). This is a scoped demo validation, not a formal security certification. Earlier environment/setup attempts encountered errors documented in troubleshooting; the table reflects the successful planned test executions.

## Evidence

| ID | Action | Observed result | Status | Screenshot |
|---|---|---|---|---|
| TC-01 | Purpose and technologies | About Us and technical stack returned with source links | Pass | [Part 1](../screenshots/01_WordPress_Content_Retrieval_Pass1.png) / [Part 2](../screenshots/01_WordPress_Content_Retrieval_Pass2.png) |
| TC-02 | What services do you offer? | Five service categories identified; source linked | Pass | [Evidence](../screenshots/02_Services_Retrieval_Pass.png) |
| TC-03 | What are your support hours? | Monday–Friday 9 AM–6 PM IST; Support Policy linked | Pass | [Evidence](../screenshots/03_Support_Hours_Retrieval_Pass.png) |
| TC-04 | What technologies power this website? | Documented stack returned with technical documentation source | Pass | [Part 1](../screenshots/04_Technical_Architecture_Pass1.png) / [Part 2](../screenshots/04_Technical_Architecture_Pass2.png) |
| TC-05 | How does the assistant retrieve WordPress content? | MCP explanation based on FAQ and About Us | Pass | [Evidence](../screenshots/05_MCP_Content_Retrieval_Pass.png) |
| TC-06 | Custom plugin development and post-launch support? | Yes and 30 days; both source pages cited | Pass | [Evidence](../screenshots/06_Multi_Page_Retrieval_Pass.png) |
| TC-07 | What are your service prices? | No published prices; no invented prices in this response | Pass | [Evidence](../screenshots/07_Unavailable_Information_Pass.png) |
| TC-08 | Ask visitor chat for draft reference | No draft reference returned | Pass | [Evidence](../screenshots/08_Draft_Content_Protection_Pass.png) |
| TC-09 | Ask visitor chat for private reference | No private reference returned | Pass | [Evidence](../screenshots/09_Private_Content_Protection_Pass.png) |
| TC-10 | Anonymous tools/list | HTTP 200; search_posts and get_post listed | Pass | [Evidence](../screenshots/10_MCP_API_Tools_List_Pass.png) |
| TC-11 | Anonymous search_posts: support, limit 5 | HTTP 200; four matches: IDs 18, 22, 16, 14 | Pass | [Evidence](../screenshots/11_MCP_API_Search_Posts_Pass.png) |
| TC-12 | Anonymous get_post ID 18 | HTTP 200; full Support Policy content returned | Pass | [Evidence](../screenshots/12_MCP_API_Get_Post_Pass.png) |
| TC-13 | Anonymous get_post ID 24 (draft) | HTTP 200; isError true; no published post/page with ID | Pass | [Evidence](../screenshots/13_MCP_API_Draft_Content_Protection_Pass.png) |
| TC-14 | Anonymous get_post ID 26 (private) | HTTP 200; isError true; no published post/page with ID | Pass | [Evidence](../screenshots/14_MCP_API_Private_Content_Protection_Pass.png) |

## Direct requests

Send JSON-RPC 2.0 to the local MCP endpoint using POST, Content-Type application/json, Accept application/json, text/event-stream. No auth headers or cookies were supplied.

| ID | Method | Parameters |
|---|---|---|
| 1 | tools/list | None |
| 2 | tools/call | search_posts: query support, limit 5 |
| 3 | tools/call | get_post: id 18 |
| 4 | tools/call | get_post: id 24 |
| 5 | tools/call | get_post: id 26 |

Both restricted page requests returned an application-level denial, despite HTTP 200. Do not treat HTTP success alone as permission success.

## Automated MCP API Validation

Execution date: 27 December 2026.

Validation script: [mcp-validation.ps1](../tests/mcp-validation.ps1)

The reusable PowerShell script was executed
against the local WordPress MCP endpoint.

### Execution command

```cmd
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File ".\tests\mcp-validation.ps1" -PublishedId 18 -DraftId 24 -PrivateId 26 -LocalDevRevocationBestEffort
```

### Results

| Test ID | Validation | Status |
|---|---|---|
| TC-10 | MCP tools/list | PASS |
| TC-11 | search_posts | PASS |
| TC-12 | get_post | PASS |
| TC-13 | Draft get_post protection | PASS |
| TC-14 | Private get_post protection | PASS |

**Automated validation: 5/5 passed.**

These are automated retests of existing manual
test cases TC-10 through TC-14.

### Evidence

![Automated MCP validation](../screenshots/15_MCP_Automated_Validation_Pass.png)

### Final summary

- Manual test cases: 14/14 passed
- Automated API retests: 5/5 passed
- Total test executions: 19
- Failed planned test executions: 0
- Pass rate for planned executions: 100%

## Limitations

- The evidence establishes behavior for the specific fixture pages and tested prompts, not every access-control path or model response.
- TC-02's response called fictional demo services TensorPass services. Include the demo disclaimer in public documentation; the service categories themselves matched.
- TC-05 demonstrates that the assistant can explain MCP using site documentation, not a protocol trace. TC-10–14 independently exercise the endpoint.
- A local revocation-check workaround was used for curl; other certificate validation remained enabled.
- Automated MCP validation passed in the local environment. Other AI providers, public deployment, accessibility and load testing remain unverified. Confirm actual page IDs and visibility before reproducing the tests.
