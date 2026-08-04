# Bundled portrait matting model

`modnet_photographic_portrait_matting.onnx` is the MODNet photographic portrait
matting model converted to ONNX. It is bundled so portrait processing remains
fully offline on Windows and Android.

- Architecture and original project: <https://github.com/ZHKKKe/MODNet>
- Model catalogue specification: <https://github.com/openvinotoolkit/open_model_zoo/tree/master/models/public/modnet-photographic-portrait-matting>
- Bundled model source: <https://huggingface.co/DavG25/modnet-pretrained-models/blob/main/models/modnet_photographic_portrait_matting.onnx>
- SHA-256: `07c308cf0fc7e6e8b2065a12ed7fc07e1de8febb7dc7839d7b7f15dd66584df9`
- License: Apache License 2.0

The model input is RGB, NCHW, `1×3×512×512`, normalized from `[0,255]` to
`[-1,1]`. The output is a `1×1×512×512` alpha matte.
