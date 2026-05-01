# Third-Party Attributions

DynamicKit builds on prior work in the iOS Metal shader community.

## Inferno

`Sources/DynamicKit/Shaders/Water.metal` was copied from
[Inferno](https://github.com/twostraws/Inferno) by Paul Hudson, used under the
MIT license. The original copyright notice is preserved at the top of the
file. Inferno's full license text is at
https://github.com/twostraws/Inferno/blob/main/LICENSE.

If additional Inferno shaders are adopted in the future, they will be added to
`Sources/DynamicKit/Shaders/` with their original headers preserved and
listed here.

## ColorfulX (referenced, no code copied)

The technique of LAB color interpolation for animated mesh gradients was
inspired by [ColorfulX](https://github.com/Lakr233/ColorfulX) by Lakr Aream
(MIT-licensed). No code was copied; any LAB-interpolation implementation in
DynamicKit is original, written from the conceptual approach.
