#!/usr/bin/env python3
"""日文樂園嘅字庫。改完行 `python3 tools/make_japanese.py`，會檢查並寫出
BlockLearningJunior/Apps/Japanese/Resources/curriculum_ja.json

規則（同中文字庫一樣）：
  * 生字同句子只可以用嗰關或者之前學過嘅假名
  * 唔好喺已經有人學緊嘅關加新假名／生字（會令小朋友跌返去嗰關）；新嘢加喺最後或者開新一關
"""
import json, os, sys

# (關名, 假名, [(生字, 圖, 廣東話意思)])
LEVELS = [
    ("あ行", "あいうえお", [("あお", "🟦", "藍色"), ("いえ", "🏠", "屋企"), ("うえ", "⬆️", "上面"), ("あい", "❤️", "愛")]),
    ("か行", "かきくけこ", [("かお", "😀", "塊面"), ("あか", "🔴", "紅色"), ("えき", "🚉", "車站"), ("あき", "🍂", "秋天"),
                      ("いか", "🦑", "魷魚")]),
    ("さ行", "さしすせそ", [("すし", "🍣", "壽司"), ("かさ", "☂️", "遮"), ("あし", "🦶", "隻腳"), ("いす", "🪑", "凳"),
                      ("うし", "🐮", "牛"), ("しお", "🧂", "鹽"), ("すいか", "🍉", "西瓜"), ("あさ", "🌅", "朝早")]),
    ("た行", "たちつてと", [("つき", "🌙", "月亮"), ("くつ", "👟", "鞋"), ("たこ", "🐙", "八爪魚"), ("くち", "👄", "個口"),
                      ("うた", "🎵", "歌"), ("とけい", "⏰", "鐘"), ("ちかてつ", "🚇", "地鐵")]),
    ("な行", "なにぬねの", [("いぬ", "🐶", "狗"), ("ねこ", "🐱", "貓"), ("さかな", "🐟", "魚"), ("にく", "🥩", "肉"),
                      ("なつ", "🏖️", "夏天"), ("かに", "🦀", "蟹"), ("きのこ", "🍄", "冬菇"), ("おかね", "💰", "錢")]),
    ("は行", "はひふへほ", [("はな", "🌷", "花"), ("ほし", "⭐", "星星"), ("ふね", "🚢", "船"), ("ひと", "🧍", "人"),
                      ("はし", "🥢", "筷子"), ("はこ", "📦", "箱"), ("ほね", "🦴", "骨頭"), ("ひこうき", "✈️", "飛機")]),
    ("ま行", "まみむめも", [("みみ", "👂", "耳仔"), ("うま", "🐴", "馬"), ("くも", "☁️", "雲"), ("あめ", "🌧️", "落雨"),
                      ("もも", "🍑", "桃"), ("むし", "🐛", "蟲"), ("かめ", "🐢", "烏龜"), ("なみ", "🌊", "海浪")]),
    ("や行同ら行", "やゆよらりるれろ", [("やま", "⛰️", "山"), ("ゆき", "❄️", "雪"), ("とり", "🐦", "雀仔"), ("さくら", "🌸", "櫻花"),
                             ("よる", "🌃", "夜晚"), ("くるま", "🚗", "車"), ("りす", "🐿️", "松鼠"), ("さる", "🐵", "馬騮"),
                             ("かえる", "🐸", "青蛙"), ("くすり", "💊", "藥"), ("はれ", "🌤️", "好天"), ("ろうそく", "🕯️", "蠟燭")]),
    ("わ、を、ん", "わをん", [("わに", "🐊", "鱷魚"), ("ほん", "📖", "書"), ("みかん", "🍊", "柑"), ("きりん", "🦒", "長頸鹿"),
                        ("らいおん", "🦁", "獅子"), ("にわとり", "🐔", "雞"), ("かわ", "🏞️", "河"), ("せんせい", "👩‍🏫", "老師"),
                        ("しんかんせん", "🚄", "新幹線")]),
]

# 句子（按可以讀到嘅先後排）：(句子, 圖)。空格同標點唔使學。
SENTENCES = [
    ("あかい いえ。", "🏠"), ("すし、おいしい。", "🍣"), ("あかい くつ。", "👟"), ("たこ、おおきい。", "🐙"),
    ("いぬ と ねこ。", "🐶"), ("さかな、おいしい。", "🐟"), ("はな は あかい。", "🌷"), ("ひと の て。", "✋"),
    ("あめ、つめたい。", "🌧️"), ("ねこ の みみ。", "👂"), ("やま に ゆき。", "🏔️"), ("さくら、きれい。", "🌸"),
    ("とり は はやい。", "🐦"), ("ほん を よむ。", "📖"), ("わに は こわい。", "🐊"), ("みかん、あまい。", "🍊"),
]

PAGES = [
    ("日本美食", "🍣🍙🍜🍡🍱🍘🍥🍢🍵🍶"), ("動物園", "🐶🐱🐼🦊🐻🐰🐯🦁🐵🐨"), ("交通工具", "🚄🚗🚌🚲✈️🚢🚁🚀🛵🚜"),
    ("節日", "🎏🎎🎋🎐🏮🎆🎇🎍⛩️🗻"), ("海洋", "🐟🐙🦀🐬🐳🦑🐠🐡🦐🐚"), ("生果", "🍎🍊🍑🍓🍇🍉🍌🍒🍈🥝"),
    ("天氣", "☀️🌧️❄️🌈⛅🌙⭐🌪️☔⚡"), ("花草", "🌸🌷🌻🌹🌺🍀🌵🎄🍁🌾"), ("玩具", "🎈🧸🪁🎮🎲🧩🪀🎯⚽🏀"),
]
BONUS = ("忍者驚喜", "🥷🏯🗾👘🎌🥋🪭🐉🦄👑🏆💎")
# 每個假名嘅例字，淨係用嚟讀出嚟（「あ。あ。あお。」）：單獨一個假名太短，聽唔清，跟住講一個由佢開頭嘅字就易分。
# 例字唔使係學過嘅（小朋友只係聽），可以有濁音。を、ん 冇字由佢開頭：を 淨係讀兩次，ん 用「ほん」。
EXAMPLES = dict(zip(
    "あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわん",
    "あお いえ うえ えき おかね かお きのこ くつ けしごむ こえ さかな しお すし せんせい そら たこ ちかてつ つき てがみ とり "
    "なつ にく ぬいぐるみ ねこ のり はな ひと ふね へや ほし まど みみ むし めがね もも やま ゆき よる らいおん りす るすばん れいぞうこ ろうそく わに ほん".split()))


def say(k):
    w = EXAMPLES.get(k)
    return f"{k}。{k}。{w}。" if w else f"{k}。{k}。"


SKIP = set(" 。、！？")


def emojis(s):
    """將一串 emoji 拆開（跟住嘅變體符號黐返前面）"""
    out = []
    for ch in s:
        if ch in "️‍" or (out and out[-1].endswith("‍")):
            out[-1] += ch
        else:
            out.append(ch)
    return out


def main():
    errors, known, seen, pics = [], set(), set(), set()
    levels = []
    for name, kana, words in LEVELS:
        for k in kana:
            if k in known: errors.append(f"假名重複：{k}")
            known.add(k)
        for w, e, m in words:
            if len(w) < 2: errors.append(f"生字要兩個假名以上：{w}")
            if w in seen: errors.append(f"生字重複：{w}")
            if e in pics: errors.append(f"圖重複：{w} {e}")
            seen.add(w); pics.add(e)
            bad = [c for c in w if c not in known]
            if bad: errors.append(f"「{w}」用咗未學嘅假名：{''.join(bad)}")
        levels.append({
            "name": name,
            "chars": [{"c": k, "say": say(k)} for k in kana],
            # 讀出嚟：先日文，再講廣東話意思
            "words": [{"c": w, "e": e, "m": m, "say": f"{w}，{m}"} for w, e, m in words],
        })
    for k, w in EXAMPLES.items():
        if k != "ん" and not w.startswith(k): errors.append(f"例字「{w}」唔係由 {k} 開頭")
    missing = [k for k in known if k not in EXAMPLES and k != "を"]
    if missing: errors.append(f"未有例字：{''.join(missing)}")
    for t, e in SENTENCES:
        bad = [c for c in t if c not in known and c not in SKIP]
        if bad: errors.append(f"句子「{t}」用咗未學嘅假名：{''.join(bad)}")
    if len({e for _, e in SENTENCES}) != len(SENTENCES): errors.append("句子嘅圖要個個唔同")
    if len(PAGES) != len(LEVELS): errors.append("貼紙頁數要同關數一樣")
    stickers = [s for _, p in PAGES + [BONUS] for s in emojis(p)]
    dup = {s for s in stickers if stickers.count(s) > 1}
    if dup: errors.append(f"貼紙重複：{' '.join(dup)}")
    if errors:
        print("\n".join(errors)); sys.exit(1)
    out = {
        "levels": levels,
        "pages": [{"name": n, "s": emojis(p)} for n, p in PAGES],
        "bonus": {"name": BONUS[0], "s": emojis(BONUS[1])},
        "sentences": [{"t": t, "e": e} for t, e in SENTENCES],
    }
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "BlockLearningJunior", "Apps", "Japanese", "Resources", "curriculum_ja.json")
    json.dump(out, open(path, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(f"{len(known)} 個假名、{len(seen)} 個生字、{len(SENTENCES)} 句")


if __name__ == "__main__":
    main()
