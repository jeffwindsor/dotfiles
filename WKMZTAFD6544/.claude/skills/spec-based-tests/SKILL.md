---
name: spec-based-tests
description: Use when writing or reviewing tests for a REST API controller — builds specification-based tests driven by *.spec.json, *Request.json and *Response.json files.
---

# Specification-Based Tests (REST APIs)

## The Pattern

Separate the API contract from the test logic using three JSON files:

| File | Purpose |
|------|---------|
| `*.spec.json` | Declares the API path (`url` field) |
| `*Request.json` | The canonical request body |
| `*Response.json` | The expected response body |

## Test Construction Steps

1. Create the three JSON files (spec, request, response)
2. Set `url` in the spec to match the `@RequestMapping` on the method under test
3. In the test:
   - Mock DAOs; configure return values to match the response spec
   - Mock collaborators; align IDs with the response spec
   - Use a **real** DTO converter (not a mock)
   - Instantiate the actual controller
   - For create operations: intercept the created object and set IDs to match the response spec
   - Extract the URL from the spec, apply any substitutions (e.g., company ID)
   - Perform the HTTP call against the controller and capture the response
   - Assert the actual response equals the spec response

## Why This Matters

The spec files become a living contract. Tests break when behavior diverges from the spec, not just when the code changes. The request/response JSON can also be reviewed by non-engineers.
