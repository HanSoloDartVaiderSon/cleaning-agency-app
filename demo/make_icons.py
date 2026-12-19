from PIL import Image, ImageDraw

def make_icon(size):
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    # Зелёный скруглённый квадрат
    r = int(size * 0.22)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=r, fill=(46, 125, 50, 255))
    # Верхняя тёмная полоса (наклонная) - как брызги/влага
    d.ellipse([size*0.18, size*0.16, size*0.42, size*0.34], fill=(255, 255, 255, 220))
    d.ellipse([size*0.58, size*0.16, size*0.84, size*0.34], fill=(255, 255, 255, 220))
    # Швабра: ручка (диагональ) и щётка
    lw = int(size * 0.07)
    # Ручка
    d.line([size*0.30, size*0.80, size*0.72, size*0.40], fill=(255,255,255,255), width=lw)
    # Навершие
    d.rounded_rectangle([size*0.16, size*0.78, size*0.30, size*0.86], radius=lw, fill=(255,255,255,255))
    # Щётка снизу
    d.rounded_rectangle([size*0.16, size*0.56, size*0.30, size*0.78], radius=lw, fill=(255,255,255,255))
    return img

import os
os.makedirs("demo", exist_ok=True)
make_icon(192).save("demo/icon-192.png")
make_icon(512).save("demo/icon-512.png")
# Служебная иконка apple-touch для iOS
make_icon(180).save("demo/icon-180.png")
print("Icons saved")