# Start a new app or component

Let `ferro-architect` write the first files.

## An app

Create the folder first. The command doesn't.

```sh
mkdir -p my-app && ferro-architect scaffold-template --template workbench --theme dark --out my-app --json
```

```json
{"schema_version":1,"ok":true,"template":"workbench","theme":"dark","out":"my-app","files":["workspace.ferro","package.ferro","package.lock","main.ferro","theme.ferro","plugger.lock","tests/app_tests.ferro"]}
```

Templates: `workbench`, `dashboard`, `settings`, `assistant`, `wizard` and `master-detail`. Themes: `dark` and `light`.

The app uses Ferro Theme for its colours. Fetch it once, then run the first tests:

```sh
cd my-app && ferro pkg fetch --frozen && ferro test .
```

The result is small: a few functions that name the template and its colours, and the tests. The screens are yours to write.

## What a template expects

```sh
ferro-architect context workbench --json
```

This lists the places a workbench has for your content, such as `titlebar.left`, `sidebar.nav` and `statusbar.right`, and the colours it uses.

## A component

```sh
mkdir -p my-app && ferro-architect scaffold-component --tier atom --domain forms --name price-tag --out my-app --json
```

It writes `src/ui/atoms/forms/price-tag.ferro` and a test. The tier is singular, such as `atom`.
