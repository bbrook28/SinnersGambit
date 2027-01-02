# Stage 12g evidence: before (Stage 12f's after) | after (Stage 12g final) pairs at 1:1 (each half at the phone's own
# pixels), one folder per group of the brief, and one contact sheet per phone (downscaled, labeled; for finding a state,
# not for judging). python scratch/stage12g/pairs.py -> build/main_screen/stage12g/final/pairs_<device>/<group>/, sheet_<device>.png
import os, glob
from PIL import Image, ImageDraw, ImageFont

BEFORE = "build/main_screen/stage12f/after"
AFTER = "build/main_screen/stage12g/final"
GROUPS = {
    "1_turn": ["a02_test_notes_top", "a21_pick_rules_sheet", "b01_before_roll", "b02_after_roll", "b03b_ledger_card",
               "b04_sin_card", "b04a_seat_card", "b06_log", "b09_pass_next", "b11_final_after_roll",
               "b20_fall_into_purgatory", "b30_nine_dice", "c01_gluttony_turn", "c02_bite_armed", "c12_strike_choice",
               "c22_deal_choice", "c31_hubris_armed", "d22_after_roll", "d23_bite_armed", "d32_after_roll",
               "d33_bite_armed", "c36_bite_on_armed_pride"],
    "2_counts": ["c11a_strike_armed_2p", "c11b_strike_armed_3p"] + ["d2*", "d3*"],
    "3_dice": ["b30_nine_dice", "b03_after_buy", "c16_loan_tag"],
    "4_purgatory": ["b20_fall_into_purgatory", "b22_in_purgatory_before_roll", "b23_escape_failed", "b24_escaped"],
    "5_cards": ["c31_hubris_armed", "c11_strike_armed", "c41_spark_out_of_turn_armed", "c02_bite_armed",
                "c12_strike_choice", "c22_deal_choice", "c05_feast_confirm"],
    "6_final": ["b10_final_before_roll", "b11_final_after_roll", "e20_last_turn_final_round"],
    "7_ledger": ["b03b_ledger_card"],
}
font = ImageFont.load_default(size=40)
missing = []
for dev in ["iphone", "iphone_max"]:
    seen = []
    for g, names in GROUPS.items():
        out = f"{AFTER}/pairs_{dev}/{g}"
        os.makedirs(out, exist_ok=True)
        full = []
        for n in names:
            if n.endswith("*"):
                full += sorted(os.path.basename(p)[:-4] for p in glob.glob(f"{AFTER}/shots_{dev}/{n}.png"))
            else:
                full.append(n)
        for n in full:
            b, a = f"{BEFORE}/shots_{dev}/{n}.png", f"{AFTER}/shots_{dev}/{n}.png"
            if not (os.path.exists(b) and os.path.exists(a)):
                missing.append(f"{dev}/{n}")
                continue
            ib, ia = Image.open(b).convert("RGB"), Image.open(a).convert("RGB")
            gap = 24
            im = Image.new("RGB", (ib.width + ia.width + gap, max(ib.height, ia.height) + 70), (40, 40, 40))
            im.paste(ib, (0, 70))
            im.paste(ia, (ib.width + gap, 70))
            d = ImageDraw.Draw(im)
            d.text((20, 12), f"before (Stage 12f)  {n}", fill=(255, 255, 255), font=font)
            d.text((ib.width + gap + 20, 12), "after (Stage 12g)", fill=(255, 255, 255), font=font)
            im.save(f"{out}/{n}.png")
            if n not in [s[0] for s in seen]:
                seen.append((n, ia))
    cols, tw = 8, 280
    th = int(tw * seen[0][1].height / seen[0][1].width)
    rows = (len(seen) + cols - 1) // cols
    sheet = Image.new("RGB", (cols * (tw + 10) + 10, rows * (th + 40) + 10), (30, 30, 30))
    d = ImageDraw.Draw(sheet)
    small = ImageFont.load_default(size=16)
    for i, (n, ia) in enumerate(seen):
        x, y = 10 + (i % cols) * (tw + 10), 10 + (i // cols) * (th + 40)
        sheet.paste(ia.resize((tw, th), Image.LANCZOS), (x, y + 30))
        d.text((x, y + 6), n[:32], fill=(230, 230, 230), font=small)
    sheet.save(f"{AFTER}/sheet_{dev}.png")
    print(dev, len(seen), "states")
print("missing:", missing or "none")
