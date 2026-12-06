"""Render the local diagram generator's SVG primitives with Pillow."""
from argparse import ArgumentParser
from pathlib import Path
import re
from xml.etree import ElementTree
from PIL import Image, ImageDraw, ImageFont


def render(path):
    svg = ElementTree.parse(path).getroot()
    width, height = (int(svg.attrib[key]) for key in ('width', 'height'))
    image = Image.new('RGB', (width, height), 'white')
    draw = ImageDraw.Draw(image)

    def number(attrs, key, default=0):
        result = attrs.get(key, str(default))
        return round(float(result.rstrip('%')) / 100 * default) if result.endswith('%') else round(float(result))

    for node in svg:
        kind, attrs = node.tag.rsplit('}', 1)[-1], node.attrib
        if kind == 'rect':
            x, y = number(attrs, 'x'), number(attrs, 'y')
            draw.rounded_rectangle((x, y, x + number(attrs, 'width', width), y + number(attrs, 'height', height)),
                                   radius=number(attrs, 'rx'), fill=attrs.get('fill'), outline=attrs.get('stroke'))
        elif kind == 'line':
            a = [number(attrs, k) for k in ('x1', 'y1', 'x2', 'y2')]
            color, stroke = attrs['stroke'], number(attrs, 'stroke-width', 1)
            if 'stroke-dasharray' in attrs:
                dx, dy = a[2] - a[0], a[3] - a[1]
                count = max(1, round((dx * dx + dy * dy) ** 0.5 / 10))
                for i in range(count):
                    first, last = i / count, (i + 0.6) / count
                    draw.line((a[0] + dx * first, a[1] + dy * first, a[0] + dx * last, a[1] + dy * last),
                              fill=color, width=stroke)
            else:
                draw.line(a, fill=color, width=stroke)
        elif kind == 'text':
            size = number(attrs, 'font-size', 14)
            bold = number(attrs, 'font-weight', 400) >= 700
            suffix = 'arialbd.ttf' if bold else 'arial.ttf'
            fonts = [Path('C:/Windows/Fonts') / suffix,
                     Path('/usr/share/fonts/truetype/dejavu') / ('DejaVuSans-Bold.ttf' if bold else 'DejaVuSans.ttf')]
            available = next((font for font in fonts if font.is_file()), None)
            font = ImageFont.truetype(str(available), size) if available else ImageFont.load_default(size=size)
            draw.text((number(attrs, 'x'), number(attrs, 'y')), node.text or '', fill=attrs['fill'], font=font, anchor='ls')
    image.save(path.with_suffix('.png'))


if __name__ == '__main__':
    parser = ArgumentParser(description=__doc__)
    parser.add_argument('files', nargs='+', type=Path)
    for diagram in parser.parse_args().files:
        render(diagram)
