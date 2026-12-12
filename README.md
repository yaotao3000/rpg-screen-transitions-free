# Six screen transitions for RPGs and visual novels

**[Try the interactive wipe](https://small-hours-assets.vercel.app/scene-transition-icons)**  ·  [Download this free starter](https://github.com/yaotao3000/rpg-screen-transitions-free/releases/tag/v2.0.0)  ·  [Full 36 masks + 20 sounds on itch.io](https://yaotao3000.itch.io/scene-transition-icons)

![Six screen transitions for RPGs and visual novels in the working Godot 4 demo](preview.png)

Freeze a wipe halfway through and look at the edge. The brush strokes in this frame come from one grayscale image. The slider changes how far the new landscape has reached.

## Run a transition

1. Unpack the [v2.0.0 download](https://github.com/yaotao3000/rpg-screen-transitions-free/releases/tag/v2.0.0) into one folder. For the desktop demo keep `engines/` beside `masks/`.
2. Import `engines/godot4/project.godot` and press **F5**. Disable Cycle, choose **Ink Brush Sweep**, then press Replay. Toggle Reverse to change direction. Godot 4.6 was used for the preview.
3. Prefer a browser? Double-click [the WebGL lab](engines/webgl/index.html) after extraction. Pick a PNG from `masks/1920x1080_png`, scrub the time slider and try a wider feather. It works locally with a file picker.

## Six ways to change a scene

| Scene cut | Mask | Sound to try |
| --- | --- | --- |
| A duel starts | Battle swirl | Soft whoosh |
| The next journal entry | Ink brush sweep | Crisp page turn |
| A spell consumes the frame | Ember dissolve | Chime wipe |
| The board resets | Diamond tile cascade | Soft whoosh |
| The terminal loses signal | Horizontal glitch bars | Glitch zip |
| A secret passage opens | Keyhole iris | Chime wipe |

All six masks are 1920 × 1080 single-channel PNGs. The four standalone sounds in `audio/wav` are 48 kHz, 16-bit stereo. Start one sound at the beginning of the wipe and let its tail finish.

## Move it into a game

**Godot 4** · Copy `TransitionPlayer.gd` and `mask_transition.gdshader` into the same folder. Attach the script to a full-rect white ColorRect named `TransitionPlayer` above the scene. Pass imported lossless textures in your own project so exports include them.

```gdscript
func reveal(a: Texture2D, b: Texture2D, mask: Texture2D) -> void:
    $TransitionPlayer.set_scenes(a, b)
    $TransitionPlayer.play(mask, 0.7)
    await $TransitionPlayer.finished
    # Install the next scene before hiding the overlay.
```

**Unity** · Copy `engines/unity` into Assets. Disable sRGB, compression and mipmaps on the mask. Choose Clamp, Bilinear and max size 2048 or higher. On a white, full-screen uGUI RawImage, add `SmallHours.MaskTransitionController` and assign the shader. Call `wipe.Play(a, b, mask, 0.7f)`.

**Ren'Py 8** · Copy `masks` and `engines/renpy/small_hours_transitions.rpy` into `game/`. In a 1920 × 1080 project, put `with sh_ink_brush_sweep` after a scene change. Resize the masks to the virtual resolution for other aspect ratios.

**WebGL** · The [fragment shader](engines/webgl/index.html) treats brightness as reveal time. Replace the two generated sky colors with two scene texture samples. Keep mask data linear. A feather of 0.035 gives a thin moving edge. The threshold travels slightly beyond both endpoints to avoid ghost pixels.

Small Hours generated the masks with math and the audio with procedural DSP. AI assisted with code and documentation. The preview is a capture of the included Godot demo.

## License

[MIT](LICENSE) for code and documentation. [CC BY 4.0](CREDITS.md) for the starter assets. Commercial use is welcome with the applicable notices. See the [copyable credit](CREDITS.md).
