

# Describe Your PR

A GitHub Action that ensures pull request descriptions are actually filled in. It compares the PR body against your repository's PR template and fails if developers left it unchanged, empty, or still containing all placeholder texts.

**Zero config required** — just add the workflow and it works with your existing PR template.

## Why?

PR templates are great for setting expectations, but they only work if people fill them in. This action turns your template from a suggestion into a requirement by catching:

- Empty PR descriptions
- Descriptions identical to the template (copy-pasted but not filled in)
- Descriptions where all placeholder/instructional texts are still present

## Quick Start

```yaml
# .github/workflows/pr-description-check.yml
name: PR Description Check

on:
  pull_request:
    types: [opened, edited]

jobs:
  check-description:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v5
      - uses: zaterka/describe-your-pr@v1
```

That's it. The action auto-detects your PR template from the standard GitHub locations.

## How It Works

1. **Finds your template** by checking these paths (in order):
   - `.github/PULL_REQUEST_TEMPLATE.md`
   - `.github/pull_request_template.md`
   - `PULL_REQUEST_TEMPLATE.md`
   - `pull_request_template.md`
   - `docs/PULL_REQUEST_TEMPLATE.md`
   - `docs/pull_request_template.md`

2. **Checks for empty descriptions** — fails immediately if the body is blank.

3. **Compares against the template** — normalizes both texts (strips HTML comments, collapses whitespace) and fails if they match.

4. **Detects unfilled placeholders** — auto-identifies instructional lines in your template (lines containing words like "please", "describe", "include", etc.) and fails if all of them are still present in the PR body. *(Note: Lines starting with `#` are ignored to avoid matching markdown headers.)*

## Inputs

| Input | Required | Default | Description |
|-------|----------|---------|-------------|
| `template-path` | No | Auto-detected | Path to your PR template file |
| `placeholders` | No | Auto-detected | Comma-separated placeholder texts that must be replaced |

## Examples

### Basic (zero config)

```yaml
- uses: zaterka/describe-your-pr@v1
```

Works if you have a PR template in any standard GitHub location.

### Custom template path

```yaml
- uses: zaterka/describe-your-pr@v1
  with:
    template-path: ".github/PULL_REQUEST_TEMPLATE/feature.md"
```

### Explicit placeholders

If auto-detection doesn't suit your template, specify the exact texts that must be replaced:

```yaml
- uses: zaterka/describe-your-pr@v1
  with:
    placeholders: "Describe your changes here,List any breaking changes"
```

### Restrict to specific branches

```yaml
on:
  pull_request:
    types: [opened, edited]
    branches: [main, development]
```

## Error Messages

The action produces clear error annotations visible directly in the PR checks:

| Scenario | Error |
|----------|-------|
| No description | `PR description is empty. Please fill in the PR template.` |
| Unchanged template | `PR description is identical to the template. Please fill in the details.` |
| Placeholders still present | `PR description still contains all placeholder texts from the template. Please replace them with actual content.` |

If no template file is found, the action emits a warning and passes (so it won't block repos without a template).

## Requirements

- The repository must have a PR template file in one of the standard locations (or specified via `template-path`)
- The workflow must include `actions/checkout` before this action (so the template file is available)

## License

MIT
