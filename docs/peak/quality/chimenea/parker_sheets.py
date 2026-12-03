"""Parker's two a6 sheets: CHIMENEA_AT_9.jpg (every scene at its last frame, with its score) and
CALLS_FOR_PARKER.jpg (the calls only he can make). Run from this folder:
    python parker_sheets.py
Edit SCENES / CALLS when a frame is re-shot."""
import os
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
FR = os.path.join(HERE, "frames")
BG, INK, DIM, GOLD, OK, HOLD = (24, 20, 28), (241, 235, 226), (168, 159, 174), (240, 176, 74), (127, 209, 122), (232, 100, 76)


def font(size, bold=False):
    for name in (("arialbd.ttf" if bold else "arial.ttf"), ("segoeuib.ttf" if bold else "segoeui.ttf")):
        try:
            return ImageFont.truetype(name, size)
        except OSError:
            pass
    return ImageFont.load_default()


def wrap(d, text, f, width):
    lines, cur = [], ""
    for w in text.split():
        t = (cur + " " + w).strip()
        if d.textlength(t, font=f) > width and cur:
            lines.append(cur)
            cur = w
        else:
            cur = t
    if cur:
        lines.append(cur)
    return lines


def sheet(out, title, subtitle, tiles, cols=2, tw=1150):
    th = int(tw * 720 / 1280)
    ft, fs, fc = font(46, True), font(22), font(20)
    d0 = ImageDraw.Draw(Image.new("RGB", (10, 10)))
    caps = [wrap(d0, c, fc, tw) for _, c, _ in tiles]
    cap_h = max(len(c) for c in caps) * 26 + 16
    sub = [l for s in subtitle for l in wrap(d0, s, fs, cols * (tw + 20) - 20)]
    head = 80 + len(sub) * 30 + 20
    rows = (len(tiles) + cols - 1) // cols
    W, H = 20 + cols * (tw + 20), head + rows * (th + cap_h + 20)
    im = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(im)
    d.text((20, 18), title, font=ft, fill=GOLD)
    for i, s in enumerate(sub):
        d.text((20, 80 + i * 30), s, font=fs, fill=INK)
    for k, ((frame, _, tone), cap) in enumerate(zip(tiles, caps)):
        x, y = 20 + (k % cols) * (tw + 20), head + (k // cols) * (th + cap_h + 20)
        path = os.path.join(FR, frame)
        if os.path.exists(path):
            im.paste(Image.open(path).convert("RGB").resize((tw, th), Image.LANCZOS), (x, y))
        else:
            d.rectangle((x, y, x + tw, y + th), outline=DIM)
            d.text((x + 20, y + 20), "missing: " + frame, font=fc, fill=HOLD)
        for j, line in enumerate(cap):
            d.text((x, y + th + 8 + j * 26), line, font=fc, fill=(tone if j == 0 else DIM))
    im.save(os.path.join(HERE, out), quality=90)
    print(out, im.size)


# (frame, caption, tone): the first caption line takes the tone.
SCENES = [
    ("w7_way_in.jpg", "The way in: 9. The arch's reveal, the pale landing, the torch and tongs; no dotted band.", OK),
    ("w7_cam_6_1.jpg", "6.1 Primer Vapor: 9. The great mask is a cast-iron pug in the hood; the vent throws you.", OK),
    ("w8_cam_6_2.jpg", "6.2 Piedra Caliente: 9. The great furnace's coal now shows as a row of lit caps under the mouth's arch (w8).", OK),
    ("w7_cam_6_3.jpg", "6.3 Geiseres Gemelos: 9. Black iron standpipes; L2 two pale stones with A's grate let in.", OK),
    ("w7_cam_6_4.jpg", "6.4 El Fuelle: a6 art at 9. Held only by your call: the bellows' sole floats over its table.", GOLD),
    ("w7_zone3_bellows.jpg", "Zone 3, the bellows deck: a6 art at 9. Same call: the stepping bellows' sole.", GOLD),
    ("w7_cam_6_5.jpg", "6.5 Escoria: 9. The kiln-domed smelter, the slag pan, the new dynamite rung (one label, a fuse).", OK),
    ("w7_cam_6_6.jpg", "6.6 La Fragua: 9. The great anvils now read as anvils: a pale steel lip, scale, the horn.", OK),
    ("w7_zone5_anvil2.jpg", "Zone 5, anvil 2: 9. Pug drop hammers with steel dies, the anvil you stand on.", OK),
    ("w7_cam_6_7.jpg", "6.7 Tiro de Chimenea: 9. The last stair door, the hood and its pipe.", OK),
    ("w7_cam_6_8.jpg", "6.8 El Ultimo Aliento: 9. Soot-brown basalt flue; L7 pale on its iron shore.", OK),
    ("w7b_cam_6_9.jpg", "6.9 La Luz: a6 art at 9 (the slit's sky now pale daylight). Held only by your call: the reaching statue.", GOLD),
    ("w7_zone8_crack.jpg", "Zone 8, the crack: a6 art at 9. Held by the chockstone's tan chunks (code) and a7's cream lip.", GOLD),
    ("w7_way_out.jpg", "The way out: a6 art at 9. Held only by a7's strata seen through the door.", GOLD),
]

CALLS = [
    ("w7_cam_6_4.jpg", "CALL 1, the bellows (6.4, zone 3): the stepping bellows' sole rises off its bracket table with the stroke. "
     "The fix is animation code: the sole stays on its bracket, the pleats and top move (recipe in bellows_forja's PARTS line). "
     "Also: the cam sits behind the sole; the lift wheels can't really lift the hammers.", GOLD),
    ("w7b_cam_6_9.jpg", "CALL 2, the reaching statue (6.9; a6.py 316-317): it stands beside you at your height in your colours and "
     "reads as a second player. Keep / take it out (as you did a5's in note 218) / re-tone it to bone stone. "
     "The sitting one by the hut is the same question.", GOLD),
    ("w7_zone8_crack.jpg", "CALL 3, the chockstone's chunks (zone 8): when it breaks, peak_things.gd _chunk_look swaps it for plain "
     "tan boxes (#A99C86) for 1.2 s, and its flint knob floats for the 8 s it is gone. Code: chunks in its own chalk colours.", GOLD),
    ("w7_way_out.jpg", "CALL 4, a7 through the door (way out, zone 8): a7's riscos_balcon and riscos_chalk_lip_balcon clip "
     "pure white (about 54,000 px at the way out) and its rock is in level strata. That is a7's art, for a7's pass.", GOLD),
    ("w7_pan.jpg", "CALL 5, the pan chains' tops (6.5): they end in the open slot behind the roof at y 541. Rings in the roof / "
     "carry the roof back to the wall / an iron hanger beam. Also new: no sparks on the anvils or drop hammers "
     "(none were ever wired: a burst at the stroke's end needs a mover hook in code), and the dynamite fuse's spark "
     "ends just above the stick (peak_things.gd ~1550: end at about (0.31, 0.02) to burn into the crimp).", GOLD),
    ("w7_cam_6_7.jpg", "Smaller ones, all yours to pick or skip: the east wall's two ring sockets in 6.7's climb band; "
     "grates 2 and 3 collide 0.256 m deeper than drawn; a per-placement tint for the cool bosses; the rake handles "
     "following the rafts; the three held flint nubs about 1.1 m before the back wall on one line; whether the "
     "right-stick look-around counts for how far cameras see.", DIM),
]

if __name__ == "__main__":
    sheet("CHIMENEA_AT_9.jpg", "LA CHIMENEA (a6): EVERY SCENE",
          ["Green: 9, signed by the scene review. Gold: the a6 art is at 9 and only your call (or a7's art) holds it. "
           "No a6 art holder is left.",
           "From the 12-02 w7 frames (6.9 from w7b, 6.2 from w8). Nothing pushed, nothing built."], SCENES)
    sheet("CALLS_FOR_PARKER.jpg", "LA CHIMENEA: CALLS FOR YOU",
          ["These hold a6's last scenes, or are code. Every one is yours to make; the art pass changes none of them."], CALLS)
