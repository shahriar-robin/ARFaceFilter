# ARFaceFilter starter asset pack

Original artwork: 5 mask textures, 11 moving parts, 5 carousel thumbnails.

- `masks/`: 2048x2048 transparent PNGs. Set one as `diffuse.contents` on the `ARSCNFaceGeometry` material.
- `parts/`: transparent PNG sprites. Put each on an `SCNPlane` that is a child of the face node.
- `filters.json`: which mask and parts make up each filter, with sizes, positions and expression triggers.
- `face_template_2048.png`: draw over this to design your own mask. Red lines are the eye, mouth and outer edges. Hide it before export.
- `preview.png`: offline render on Apple's neutral face mesh. Not a device screenshot.

## Reading filters.json

- Units are metres in ARKit face space: +y up, +z out of the face. `left` parts sit at negative x.
- `pivot` is the point that stays fixed when the part scales or rotates. For `SCNPlane`, set `SCNNode.pivot` to match.
- `drivers` map a blend shape to a property. Clamp the value to `input`, then interpolate to `output`.
- `scaleY`, `scaleUniform` and `opacity` drivers set a multiplier. `positionY` (metres) and `rotationZDeg` are added to the base value.
- `mouthSmile` is not an ARKit name. Average `.mouthSmileLeft` and `.mouthSmileRight`.
- Map names to `ARFaceAnchor.BlendShapeLocation` constants with a `switch`. Do not assume the JSON names equal the raw values.
- `blendMode: "add"` means `SCNMaterial.blendMode = .add`.

Positions were tuned on the neutral mesh. Expect to adjust them by a few millimetres on a real face.

The template is drawn from the mesh in Apple's "Tracking and visualizing faces" sample. See that sample's license.
