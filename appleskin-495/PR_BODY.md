# Remove obsolete JEIRenderHelperMixin

Fixes #495.

## Problem

With JEI 32.5+ installed, `appleskin.jei.mixins.json:JEIRenderHelperMixin` fails to apply at startup:

```
Mixin apply for mod appleskin failed appleskin.jei.mixins.json:JEIRenderHelperMixin from mod appleskin
-> mezz.jei.fabric.platform.RenderHelper: InvalidInjectionException Invalid descriptor ...
Expected (GuiGraphicsExtractor;List;II;Font;ItemStack;ClientTooltipPositioner;CallbackInfoReturnable;)V
```

In JEI 32.5, `RenderHelper.renderTooltip` gained a `ClientTooltipPositioner` parameter, lost its 6-arg overload, and now returns `boolean`, so the `@Inject` handler descriptor no longer matches anything. (Note `require = 0` doesn't save us here — an invalid callback descriptor is still a hard error.)

## Why delete it instead of updating the signature

The mixin existed to swap our `OrderedText`-smuggled `FoodOverlayTextComponent` for an `Either.right(TooltipComponent)` before JEI mapped the tooltip list, so JEI wouldn't flatten it into an empty string. JEI no longer does that flattening:

* Before 32.5, JEI's `RenderHelper.createClientTooltipComponents` mapped text lines through `font.split(text, 400)` → `ClientTooltipComponent.create(FormattedCharSequence)`.
* In current JEI (26.4 branch), `TooltipLayout.create` does the same via `font.split(...)` / `Language.getVisualOrder(...)` → `ClientTooltipComponent.create(FormattedCharSequence)`.

That path is exactly what `ClientTooltipComponentMixin` already intercepts (`FoodOverlayTextComponent.fromLine` / `FoodOverlay`), so the smuggled `Either.right` is redundant: JEI renders the food overlay through the normal vanilla tooltip-component route.

This matches the report in #495 — the mixin never applied in those tests (a failed mixin injects nothing), and the food values still showed in JEI's item list and recipe screens with JEI 32.5.0.18 on Minecraft 26.4.1.

## Changes

* Delete `java/squeek/appleskin/mixin/JEIRenderHelperMixin.java`
* Delete `resources/appleskin.jei.mixins.json` (nothing left in it)
* `resources/fabric.mod.json`: drop the optional `appleskin.jei.mixins.json` entry, leaving only `appleskin.mixins.json`
* `build.gradle` / `gradle.properties`: remove the now-unused `mezz.jei:jei-26.4-fabric` `compileOnly` dependency and `jei_version` property — nothing references JEI at compile time anymore (`grep -ri jei` on the tree comes up empty)

## Testing

* No remaining `mezz.jei` references; `fabric.mod.json` still parses and only lists `appleskin.mixins.json`.
* In-game verification is the one from #495: with the mixin failing to apply on JEI 32.5.0.18 / MC 26.4.1, food values render in the JEI item list, recipe screens, and the vanilla inventory tooltips.
* I could not run the Gradle build locally (no Maven access for dev dependencies), so a CI/packaging check on your side is worthwhile — the diff only deletes a mixin class + its config and drops an unused `compileOnly` dependency.

The same mixin still exists on `26.2-fabric` / `26.3-fabric`; those target older JEI versions, so I deliberately left them alone.
