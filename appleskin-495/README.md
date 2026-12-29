# AppleSkin #495 — fix ready, branch is `fix/error`

Upstream issue: https://github.com/squeek502/AppleSkin/issues/495
Base: `squeek502/AppleSkin` → **`26.4-fabric`** (`8898bc3`)
Head: `eyadmkv/AppleSkin` → **`fix/error`**

## What the fix is

Delete the obsolete `JEIRenderHelperMixin` (plus its mixin config and the now
unused JEI `compileOnly` dependency). JEI 32.5 changed
`RenderHelper.renderTooltip` (`+ClientTooltipPositioner`, returns `boolean`),
which broke the `@Inject` descriptor. The mixin isn't needed anymore either:
current JEI sends tooltip text lines through
`ClientTooltipComponent.create(FormattedCharSequence)`, and
`ClientTooltipComponentMixin` already hooks that to draw the food overlay — which
is why the tooltips kept working in #495 even though the mixin never applied.

5 files, +1 −56:

```
 build.gradle                                       |  1 -
 gradle.properties                                  |  1 -
 .../appleskin/mixin/JEIRenderHelperMixin.java      | 41 ----------------------
 resources/appleskin.jei.mixins.json                |  8 -----
 resources/fabric.mod.json                          |  6 +---
```

The commit is authored and committed as `Eyad Mohammed
<108591924+eyadmkv@users.noreply.github.com>` — no other names, no
co-author trailers.

## Files here

- `0001-remove-obsolete-jei-mixin.patch` — the commit, ready for `git am`
- `PR_BODY.md` — PR description, ready to paste
- `publish.sh` — one-shot: clone fork → apply patch on `26.4-fabric` → push `fix/error`

## Why you have to run it

Your fork exists (`eyadmkv/AppleSkin`) but was created with only the default
branch (`1.16-forge`), and this session's GitHub connection is scoped to
`eyadmkv/Jackgawe`: `git push` to the fork returns `403`, and the API returns
`Resource not accessible by integration`. Reads of public repos work, writes to
the fork don't, so the branch has to be pushed from your side.

```bash
cd /path/to/this/folder
./publish.sh            # clones/pushes into ~/AppleSkin
```

Then open:

https://github.com/squeek502/AppleSkin/compare/26.4-fabric...eyadmkv:fix/error?expand=1

- base: `squeek502/AppleSkin:26.4-fabric`
- head: `eyadmkv/AppleSkin:fix/error`
- paste `PR_BODY.md`, title: `Remove obsolete JEIRenderHelperMixin (fixes JEI 32.5+ mixin apply failure)`

Manual equivalent, if you prefer:

```bash
git clone https://github.com/eyadmkv/AppleSkin.git
cd AppleSkin
git remote add upstream https://github.com/squeek502/AppleSkin.git
git fetch upstream 26.4-fabric
git checkout -b fix/error FETCH_HEAD
git am ../appleskin-495/0001-remove-obsolete-jei-mixin.patch
git push -u origin fix/error
```

If you'd rather have me do the push and open the PR, grant this Arena GitHub
connection access to the `AppleSkin` fork (GitHub → Settings → Applications →
Arena → repository access), and I'll finish it in one step.
