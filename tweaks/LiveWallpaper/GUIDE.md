# Making an animated background for LiveWallpaper

A background is a **folder** in [backgrounds/](backgrounds), with two files:

- `config.json`: its name, **its colors** and a few values for the engine;
- `shader.glsl`: its drawing (WebGL 2).

The engine ([tweak.js](tweak.js)) does not need any change. It takes care of the rest: placement, lock, pause and resume, zoom, colors, battery. The settings in jinsb are the same for every background.

- [The steps](#the-steps)
- [config.json](#configjson)
- [shader.glsl](#shaderglsl)
- [Reusing a shader from the web](#reusing-a-shader-from-the-web)
- [What the shader receives](#what-the-shader-receives)
- [Reacting to the lock and to the Home Screen](#reacting-to-the-lock-and-to-the-home-screen)
- [Settings and palettes](#settings-and-palettes)
- [Performance](#performance)
- [How the engine works](#how-the-engine-works)
- [Publishing and testing](#publishing-and-testing)
- [Troubleshooting](#troubleshooting)

## The steps

1. Create `backgrounds/<name>/` with its two files. The easiest way: copy an existing background, then change its `id` and `title`.
   It then shows up by itself in the "Background" list.
2. Look at it on a computer, from the root of the repo: `python3 preview.py`, then open the address shown.
   Reload the page after each change. The buttons replay the lock, the wake-up, the Home Screen and the notification shade.
3. [Publish](#publishing-and-testing), then test on the iPhone.

**To remove a background**, delete its folder.

Good ones to learn from: [silk](backgrounds/silk) (short, a lit relief), [paper](backgrounds/paper) (the sun sets on the lock screen), [hyperspace](backgrounds/hyperspace) (an effect seen only during the change), [dots](backgrounds/dots) (a 3D surface), [sea](backgrounds/sea) (a shader from the web).

## config.json

The one of Hyperspace:

```json
{
  "id": "hyper",
  "title": "Hyperspace",
  "base": 1.6,
  "pace": 4.6,
  "lock": 6.5,
  "colors": ["#050914", "#2C4A7C", "#7FB2E8", "#F0F8FF"]
}
```

| Field | Role |
|---|---|
| `id` | unique identifier, in lowercase letters |
| `title` | name shown in the list |
| `base` | pixels computed per point of the screen, before the chosen quality: `0.6` for something blurry, `1` to `1.2` for a heavy drawing, `2` for thin lines. `High` doubles it, `Low` takes 65% of it, never more than the density of the screen (3) |
| `pace` | pace of the change towards the Home Screen: `5.6` ≈ 1 s, smaller = slower |
| `lock` | optional: pace of the change towards the lock screen, when it has to differ |
| `colors` | the colors of the background, `A` to `D`: background, then three colors from the lowest to the highest |
| `credit` | title, author, address and licence, for a drawing that comes from elsewhere |

`build.py` checks all of this and tells which file to fix.

## shader.glsl

A `void main()` that ends with `done(color)`. The header (`#version 300 es`, precision, uniforms) is added by itself. For example, rings:

```glsl
// Rings that move outwards; they tighten and light up on the way to the Home Screen.
void main(){
  vec2 u = uv(1.2);                                  // centered; 1.2: magnification on the Home Screen
  float r = length(u);
  float wave = r * 6. - T * .25;
  float ring = exp(-pow(abs(fract(wave) - .5) * mix(5., 9., Z), 2.));
  vec3 c = A + pal(r) * ring * mix(.35, .9, Z);      // brighter on the Home Screen
  done(c * (1. - .3 * min(r, 1.5)));
}
```

## Reusing a shader from the web

**The licence comes first.** Unless it says otherwise, a Shadertoy shader is under CC BY-NC-SA: do not put it in this repo. Look for "CC0" or "MIT" in its header, and also check the pieces it borrows from others. A good place to look: the [hacks/glx/glsl](https://github.com/Zygo/xscreensaver/tree/master/hacks/glx/glsl) folder of XScreenSaver, whose shaders are used with their authors' permission.

1. Replace `void mainImage(out vec4 o, in vec2 f)` with `void main()`, and the last write to `o` with `done(color)`.
2. Replace `iTime` with `T`, `iResolution.xy` with `R`, `fragCoord` with `gl_FragCoord.xy`.
3. Rename any variable called `R`, `P`, `T`, `Z`, `H`, `V`, `S`, `A`, `B`, `C` or `D`: the engine uses these names.
4. Replace its colors with `A` to `D`, and give `Z` something to do.
5. Fill in `credit`. The text of the MIT licence is already in `tweak.js`.

Images, sound and multiple passes (`iChannel0`…) do not exist here.

## What the shader receives

| Uniform | Content |
|---|---|
| `vec2 R` | size of the picture, in pixels |
| `float P` | pixels per point: multiply by `P` for a constant thickness on screen |
| `float T` | the time, in seconds, already multiplied by the chosen speed. It slows down, stops and starts again by itself |
| `float Z` | the place: `0` lock screen or shade, `1` Home Screen |
| `float H` | the pace of the change, with its direction: `0` to `1` towards the Home Screen, `0` to `-1` towards the lock screen, `0` the rest of the time |
| `float hour` | the time of day, from `0` to `12`, with its fraction. For a clock only ([sysconf](backgrounds/sysconf)) |
| `float V` | the motion: `1` normal, `0` still |
| `float S` | the chosen size (already applied by `uv()` and `scr()`) |
| `vec3 A`, `B`, `C`, `D` | background color, then three colors from the lowest to the highest |

| Function | Role |
|---|---|
| `vec2 uv(float z)` | position from the center, `1.0` = 390 points. `z`: magnification reached on the Home Screen (`1.` = none) |
| `vec2 scr()` | position from the center, `1.0` = the short side of the screen. For 3D cameras |
| `mat2 rot(float a)` | rotation: `p.xz = rot(a) * p.xz;` |
| `vec3 pal(float x)` | gradient `B` → `C` → `D`, for `x` from 0 to 1 |
| `float gn(vec3 p)` | smooth noise, about -0.6 to 0.6. Put `T` in `p.z` to animate it |
| `vec3 h33(vec3 p)` | three random values from 0 to 1, per whole cell |
| `void done(vec3 c)` | to be called at the end: grain against banding, and the pixel itself |

**Never animate with another clock than `T`**, or the smooth stop no longer works.

## Reacting to the lock and to the Home Screen

| Moment | `Z` | `V` and `T` |
|---|---|---|
| Home Screen | 1 | moving |
| Notification shade open | goes to 0 as soon as the gesture starts | **keep going**: the shade never stops the animation |
| Lock | goes to 0 as soon as the button is pressed | stop within 0.6 s |
| Always-On display | 0 | still, no frame is computed |
| Wake-up, still locked | 0 | start again within 0.6 s, from the same place |
| Arrival on the Home Screen | goes to 1 | moving |

- `Z` is not a switch: it slides from 0 to 1 and may turn around on the way. Write blends (`mix(far, near, Z)`), not `if`s.
- Do not tie anything to an exact value of `Z`, and do not multiply `T` by `Z` or `V`: the drawing would jump. Adding them is safe.
- An effect seen only during the change: `4. * Z * (1. - Z)`. Only towards the Home Screen: `max(H, 0.)`. Only towards the lock screen: `max(-H, 0.)`.
- Keep the lock discreet: the picture stops within 0.6 s, and a long effect would freeze halfway.
- The picture shown once stopped stays on screen: it has to look good still, and not be too bright.

## Settings and palettes

The rows of [package.json](package.json) apply to **every** background: background, colors, speed, size, refresh rate, quality, custom colors.
`build.py` fills in the list of backgrounds (`"options": "backgrounds"`) and the list of colors (`"options": "palettes"`), to which it adds "From the background" and "Custom".

A background has no settings of its own, on purpose: jinsb's settings page is a plain list, without groups, and a row cannot be hidden depending on another one. `note` rows are all shown together, at the bottom.

**A palette** is one line in [palettes.json](palettes.json): background, then three colors from the lowest to the highest. It shows up in the "Colors" list.
With a `#000000` background, `done()` adds no grain: black stays truly black (OLED). To benefit from it, do not brighten `A` where nothing is drawn.

## Performance

The wallpaper runs at 60 frames a second, or 30 or 120 depending on the "Refresh rate" setting, and at 30 at most while an app is in front. At 120 Hz there are 8 ms per frame, and iOS may go back to 60 (heat, Low Power Mode). The inner screen is 669 × 951 points: with `base: 2`, that is 2.5 million pixels per frame.

- A drawing made with fewer pixels than the screen is enlarged with smooth curves (the `smooth` shader of `tweak.js`), except in `Low`. It cannot repair a hard edge: soften edges over about one pixel in the shader, with `smoothstep()` or with the share of the pixel that is covered ([towers](backgrounds/towers) does it for its pillars).
- Lower `base` first: it is the simplest gain. Something blurry needs no more than `0.6`.
- Count the calls to `gn()` per pixel: aim for fewer than 6 with `base: 2`.
- For a relief or a light, prefer `dFdx()` and `dFdy()` to computing the drawing again next to the pixel (Topographic went from 18.5 to 8.4 ms per frame that way, on a test Mac).
- Bound the loops and leave them early (`break`).
- A shader from the web is often meant for a big graphics card. Lower `base`, then the number of steps in its loops.
- A background is compiled the first time it is shown: a long shader may take several seconds.
- **In `tweak.js`, outside the page, every millisecond counts**: that code runs on SpringBoard's main thread, the one of iOS's animations. No list of windows during a transition, no fast timer.
- **Room is limited.** The built script must stay under 196,608 bytes (it takes about 50,000), otherwise it can no longer live in SpringBoard. So ThreeJS (about 690 KB) does not fit.

### Why WebGL and not Metal?

On iOS, WebKit already runs WebGL on top of Metal: the shader ends up compiled for the GPU either way, and the GPU is what costs the most here.

Metal could be driven from a jinsb script, but every frame would then be prepared in JavaScript on SpringBoard's main thread. A slow frame would make iOS itself stutter, and a mistake could bring SpringBoard down. With WebKit, the drawing lives in other processes: if the page crashes, it is loaded again.

## How the engine works

`tweak.js` has two halves. **The page** (`PAGE`, with the backgrounds put in place by `build.py`) is HTML shown by a `WKWebView`: it draws. **The rest** runs in SpringBoard: it places the view and sends the page `LW(number, settings, running, home, slow, time)`. The page answers in its title, and a lost message is sent again.

Seen on an iPhone Duo (iPhone19,4), iOS 27.2.1. To be checked again on another version:

- **Two wallpaper windows**, `_SBWallpaperSecureWindow`, one per screen. The view is placed in each one, above iOS's wallpaper. The page of the screen that is off is `hidden`.
- **The mirrors.** During the lock, the lock screen holds a `PBUIPortalReplicaEffectView` with a `_UIPortalView` that copies the **original** wallpaper on top of everything. The tweak replaces its source (`setSourceView:`) with its own view, and gives it back when switched off. Without this, the old wallpaper comes back for a second or two.
- **The lock** is `-[SBLockScreenManager lockUIFromSource:withOptions:]`. The `lockstate` and `lockcomplete` notifications, like `isUILocked`, are **also true for the shade**: never use them to stop the animation.
- **The screen**: `BLSBacklight.sharedBacklight.backlightState` is 2 when on, 1 when always-on, 0 when off (the last one is assumed). It follows the wake-up almost a second late. `SBBacklightController` and `SBCoverSheetPresentationManager` did not answer to `sharedInstance`.
- **The shade**: the `coverSheetSlidingViewController:…` methods of `SBCoverSheetPresentationManager` announce the start of the gesture and its end.
- **120 Hz**: WebKit limits pages to 60 frames a second. The tweak turns off the `PreferPageRenderingUpdatesNear60FPSEnabled` option (`WKPreferences _features`, `_setEnabled:forFeature:`) when the view is made. To be confirmed on the iPhone.
- **The app in front**: the detection is not confirmed on the iPhone yet.

Limits of jinsb scripts: the engine that lives in SpringBoard has no `setPref`, and a script cannot make a block with arguments (so no answer from `evaluateJavaScript`, hence the title).

## Publishing and testing

1. Raise `version` in `package.json`.
2. `python3 build.py`, then commit and push. GitHub's cache may delay the update by about five minutes.
3. On the iPhone: switch the tweak off, respring, refresh the source, update, Inject.
4. Check:
   - lock from the Home Screen: smooth stop, the old wallpaper does not show;
   - still Always-On display, then wake-up from the same place;
   - shade opened, closed, then pulled halfway and released: the animation goes on;
   - iPhone folded and unfolded;
   - a few palettes, including OLED;
   - a few minutes of use, without heat or stutter.

The preview does not replace the iPhone: it has neither SpringBoard, nor the mirrors, nor the heat.

## Troubleshooting

The tweak writes its errors in jinsb's **Log** tab.

| Symptom | Where to look |
|---|---|
| Plain color, no drawing | `page: …` in the Log tab, or in red in the preview: a GLSL error |
| The new background does not show up | folder outside `backgrounds/`, `build.py` not run, or version not raised |
| The old wallpaper shows during the lock | `not on this iOS: PBUIPortalReplicaEffectView …` in the Log tab |
| The animation does not stop, or stops at the wrong time | another `not on this iOS: …` line: a method is missing on this version |
| Steps along the edges | a hard edge in the shader: soften it over one pixel. Otherwise raise `base`, or "Quality" in the settings |
| Stutters | drawing too heavy: lower `base`, or "Quality" in the settings |
| Nothing happens | "Stay without jinsb" is off (gear of the Log tab) |
