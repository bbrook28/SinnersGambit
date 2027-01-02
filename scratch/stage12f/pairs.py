# Stage 12f evidence: before | after pairs of every action card state at 1:1 (each half at the phone's own pixels), and
# one contact sheet per phone of the after shots of those states (downscaled, labeled; for finding a state, not judging).
# python scratch/stage12f/pairs.py  -> build/main_screen/stage12f/pairs_<device>/ and sheet_<device>.png
import os, sys
from PIL import Image, ImageDraw, ImageFont

ROOT = "build/main_screen/stage12f"
CARDS = ["b12_final_strike_armed_free", "c02_bite_armed", "c04_bite_armed_p3_refused", "c05_feast_confirm",
         "c11_strike_armed", "c11a_strike_armed_2p", "c11b_strike_armed_3p", "c12_strike_choice", "c21_deal_armed",
         "c22_deal_choice", "c31_hubris_armed", "c34_superiority_confirm", "c35_superiority_armed",
         "c36_bite_on_armed_pride", "c41_spark_out_of_turn_armed", "c42_spark_armed_own_turn", "c51_whisper_armed",
         "c60_charm_armed", "c70_glance_armed", "c72_grasp_two_to_copy", "c73_grasp_feast_confirm_or_result",
         "c81_aura_armed", "d23_bite_armed", "d26_charm_two_players", "d33_bite_armed"]
font = ImageFont.load_default(size=40)
missing = []
for dev in ["iphone", "iphone_max"]:
    out = f"{ROOT}/pairs_{dev}"
    os.makedirs(out, exist_ok=True)
    thumbs = []
    for n in CARDS:
        b = f"{ROOT}/before/shots_{dev}/{n}.png"
        a = f"{ROOT}/after/shots_{dev}/{n}.png"
        if not (os.path.exists(b) and os.path.exists(a)):
            missing.append(f"{dev}/{n}")
            continue
        ib, ia = Image.open(b).convert("RGB"), Image.open(a).convert("RGB")
        gap = 24
        im = Image.new("RGB", (ib.width + ia.width + gap, max(ib.height, ia.height) + 70), (40, 40, 40))
        im.paste(ib, (0, 70))
        im.paste(ia, (ib.width + gap, 70))
        d = ImageDraw.Draw(im)
        d.text((20, 12), f"before (ef62d2e)  {n}", fill=(255, 255, 255), font=font)
        d.text((ib.width + gap + 20, 12), "after (Stage 12f)", fill=(255, 255, 255), font=font)
        im.save(f"{out}/{n}.png")
        thumbs.append((n, ia))
    cols, tw = 7, 300
    th = int(tw * thumbs[0][1].height / thumbs[0][1].width)
    rows = (len(thumbs) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * (tw + 10) + 10, rows * (th + 40) + 10), (30, 30, 30))
    d = ImageDraw.Draw(sheet)
    small = ImageFont.load_default(size=16)
    for i, (n, ia) in enumerate(thumbs):
        x, y = 10 + (i % cols) * (tw + 10), 10 + (i // cols) * (th + 40)
        sheet.paste(ia.resize((tw, th), Image.LANCZOS), (x, y + 30))
        d.text((x, y + 6), n[:34], fill=(230, 230, 230), font=small)
    sheet.save(f"{ROOT}/sheet_{dev}.png")
    print(dev, len(thumbs), "pairs")
print("missing:", missing or "none")
