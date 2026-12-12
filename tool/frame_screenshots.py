"""把 build/store/raw/ 里的原始截图排成 Play 商店图（Notion 风格：白底、黑色大字、手机画面）。

    flutter test tool/store_screenshots_test.dart
    python tool/frame_screenshots.py

输出到 build/store/<语言>/：01.png… 五张手机截图（1080×1920），feature.png 置顶大图（1024×500）。
字体用思源黑体（Noto Sans SC，免费可商用），读本机 C:/Windows/Fonts/NotoSansSC-VF.ttf。
"""
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
RAW = ROOT / 'build' / 'store' / 'raw'
OUT = ROOT / 'build' / 'store'
FONT = 'C:/Windows/Fonts/NotoSansSC-VF.ttf'
ICON = ROOT / 'design' / 'play-icon-512.png'

INK = (34, 32, 28)
GREY = (98, 94, 87)
LINE = (224, 222, 216)
W, H = 1080, 1920

# 顺序就是商店里的顺序：最能说明 App 的放前面。
SHOTS = ['2-family', '1-home', '5-person', '3-circle', '4-memories']

TEXT = {
    'zh-CN': {
        '2-family': ('家族关系，一目了然', '称呼自动算好，表舅堂姐不再叫错'),
        '1-home': ('生日纪念日，不再错过', '农历生日也能提前提醒'),
        '5-person': ('你叫 TA 什么，TA 叫你什么', '每个人的家人和回忆都在这里'),
        '3-circle': ('朋友按圈子分好', '同学、同事、骑行搭子，打个标签就行'),
        '4-memories': ('记下一起的日子', '照片、人情往来，都在时间线里'),
        'feature': ('Folks 身边人', '记住身边的人，和一起的日子'),
    },
    'zh-TW': {
        '2-family': ('家族關係，一目了然', '稱呼自動算好，表舅堂姐不再叫錯'),
        '1-home': ('生日紀念日，不再錯過', '農曆生日也能提前提醒'),
        '5-person': ('你叫 TA 什麼，TA 叫你什麼', '每個人的家人和回憶都在這裡'),
        '3-circle': ('朋友按圈子分好', '同學、同事、騎行搭子，打個標籤就行'),
        '4-memories': ('記下一起的日子', '照片、人情往來，都在時間線裡'),
        'feature': ('Folks 身邊人', '記住身邊的人，和一起的日子'),
    },
    'en-US': {
        '2-family': ('Your family at a glance', 'Folks works out what to call everyone'),
        '1-home': ('Never miss a birthday', 'Lunar birthdays and anniversaries too'),
        '5-person': ('Who is who, both ways', 'Family and memories on every page'),
        '3-circle': ('Friends, sorted by circle', 'Classmates, coworkers, cycling buddies'),
        '4-memories': ('Keep the days you share', 'Photos and gifts on one timeline'),
        'feature': ('Folks', 'Remember your people and the days you share'),
    },
}


def font(size, weight):
    f = ImageFont.truetype(FONT, size)
    f.set_variation_by_axes([weight])
    return f


def centered(draw, y, text, f, fill):
    w = draw.textlength(text, font=f)
    draw.text(((W - w) / 2, y), text, font=f, fill=fill)


def rounded(img, radius):
    mask = Image.new('L', img.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle(
        [0, 0, img.width - 1, img.height - 1], radius=radius, fill=255)
    img = img.convert('RGBA')
    img.putalpha(mask)
    return img


def screenshot(lang, name):
    title, sub = TEXT[lang][name]
    canvas = Image.new('RGB', (W, H), 'white')
    draw = ImageDraw.Draw(canvas)
    centered(draw, 130, title, font(68, 700), INK)
    centered(draw, 240, sub, font(38, 400), GREY)

    # 手机画面：宽 820，圆角，细边框；底部出血，画面更大。
    phone = Image.open(RAW / lang / f'{name}.png').convert('RGB')
    pw = 820
    phone = phone.resize((pw, round(phone.height * pw / phone.width)), Image.LANCZOS)
    x, y = (W - pw) // 2, 380
    border = 3
    frame = Image.new('RGB', (pw + border * 2, phone.height + border * 2), LINE)
    frame = rounded(frame, 56)
    canvas.paste(frame, (x - border, y - border), frame)
    phone = rounded(phone, 54)
    canvas.paste(phone, (x, y), phone)
    return canvas


def feature(lang):
    title, sub = TEXT[lang]['feature']
    fw, fh = 1024, 500
    canvas = Image.new('RGB', (fw, fh), 'white')
    draw = ImageDraw.Draw(canvas)
    icon = rounded(Image.open(ICON).convert('RGB').resize((200, 200), Image.LANCZOS), 44)
    tf, sf = font(76, 700), font(34, 400)
    gap = 56
    # 两边至少留 80px：副标题太长就缩字号。
    while 200 + gap + draw.textlength(sub, font=sf) > fw - 160:
        sf = font(sf.size - 2, 400)
    tw = max(draw.textlength(title, font=tf), draw.textlength(sub, font=sf))
    x = (fw - (200 + gap + tw)) / 2
    canvas.paste(icon, (round(x), (fh - 200) // 2), icon)
    tx = x + 200 + gap
    draw.text((tx, 160), title, font=tf, fill=INK)
    draw.text((tx, 270), sub, font=sf, fill=GREY)
    return canvas


def main():
    for lang in TEXT:
        out = OUT / lang
        out.mkdir(parents=True, exist_ok=True)
        for i, name in enumerate(SHOTS, 1):
            screenshot(lang, name).save(out / f'{i:02}.png')
        feature(lang).save(out / 'feature.png')
        print('ok', out)


if __name__ == '__main__':
    main()
