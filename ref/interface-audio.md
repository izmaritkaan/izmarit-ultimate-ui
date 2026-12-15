# Interface audio and control feedback

Treat UI audio as player feedback. Keep it local and route it independently from music, movement, world effects and combat. Preserve the project's input mapping and existing master volume. Confirm the artist's sound rights before importing external audio.

## A small vocabulary

Use `templates/InterfaceAudio.luau` as a child ModuleScript of the client interface. It references built-in Roblox content. The template does not contain sound files.

```lua
local audio = require(script:WaitForChild("InterfaceAudio")).mount(script)
script.Destroying:Connect(audio.destroy)
audio.volume(0.5)
button.MouseEnter:Connect(function() audio.play("focus") end)
button.Activated:Connect(function() audio.play("select") end)
```

Use focus for keyboard, gamepad and mouse focus changes, press for navigation, select for a committed choice, enter for confirmation, back for cancel, and enable or disable for toggles. Trigger one semantic cue per action. A screen opening under the cursor should not interrupt the confirmation. Give focus a short debounce and cancel unfinished notes when a different action wins. Use button.Activated to cover keyboard, pointer and gamepad. Keep press graphics inside a stationary hitbox. Keep input working with sound muted or an asset unavailable.

## Test the mix

1. Inspect AudioPlayer.IsReady and Wire.Connected on a running client. Avoid a pool per button. Check the voice count after fast navigation and after respawn.
2. Use a temporary AudioAnalyzer wired only to the UI sources. Measure activation, muted navigation, half volume, full volume and back. Remove test taps after the test. The peak reading verifies the signal and relative gain, not the subjective quality of playback.
3. Check clipping and focus spamming. Compare quiet focus, clear commit and distinct back sounds by listening when possible. Never raise or change the user's system volume. Volume settings are per session unless the game explicitly stores them.
4. Recheck text contrast while the button is held. Verify the sound control remains operable when muted. Test user-visible names with the intended language, font, and actual row count.

