# foto-3d: una foto con movimiento de cámara en profundidad

1. `npm i img-auto-parallax three@0.170.0` (trae el modelo de profundidad, Apache-2.0) y `pip install onnxruntime pillow numpy`.
2. `python depth.py foto.jpg node_modules/img-auto-parallax/models/depth-anything-v2-small-q4f16.onnx foto.depth.png`
3. Serví la carpeta (`python -m http.server 8792`) y renderizá:
   `node rec.cjs "img=foto.jpg&depth=foto.depth.png&dur=8&amt=0.55" frames 8 30`
   (`par.html` toma `w`, `h` para el tamaño, por defecto 1080x1920; `amt` es la cantidad de relieve.)
4. `ffmpeg -framerate 30 -i frames/%04d.png -c:v libx264 -crf 19 -pix_fmt yuv420p out.mp4`
