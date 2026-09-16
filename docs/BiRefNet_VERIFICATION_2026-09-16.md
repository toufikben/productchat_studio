# BiRefNet Verification

The official model source is https://huggingface.co/onnx-community/BiRefNet_lite-ONNX.

The selected artifact is `onnx/model_fp16.onnx`, downloaded from `https://huggingface.co/onnx-community/BiRefNet_lite-ONNX/resolve/main/onnx/model_fp16.onnx?download=true`.

The verified file size is 114,538,221 bytes. The verified SHA-256 is `d39b897ceb16ae654c1731f3dba0cf9b368d9cae74b5a57459b455cc8bfec402`.

Local ONNX metadata inspection reported IR version 8, opset 17, one input named `input_image` with element type FLOAT (ONNX type 1) and shape `[1, 3, 1024, 1024]`, and one output named `output_image` with element type FLOAT and shape `[1, 1, 1024, 1024]`.

The model was not added to Git because it is a large generated/downloaded artifact. The application should download it through ModelManager and verify the SHA-256 before treating it as ready.

The official `preprocessor_config.json` specifies resize to `1024x1024`, rescaling by `1/255`, and ImageNet normalization with mean `[0.485, 0.456, 0.406]` and standard deviation `[0.229, 0.224, 0.225]`. The native bridge applies this preprocessing and applies sigmoid to the output mask as directed by the model card.
