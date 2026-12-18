#!/usr/bin/env python3
"""Split the existing aligned atlases at the golfer's grip, without redrawing."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageChops

art = Path(__file__).resolve().parents[1] / "art" / "avatars"
# Tight polygons include only the exposed club, outside the hand/body silhouette.
# Grip/hand overlap stays in the body atlas so the foreground fingers stay intact.
zones = {
 "male": [
 [(119,155),(127,161),(185,223),(188,244),(158,240)],
 [(271,45),(306,16),(327,16),(329,37),(305,37),(274,50)],
 [(528,151),(535,160),(586,224),(588,243),(560,242)],
 [(602,63),(657,45),(662,55),(624,71),(622,91),(600,92)],
 [(127,388),(133,389),(150,498),(146,508),(121,506),(119,400)],
 [(343,390),(354,391),(362,504),(328,506),(329,485)],
 [(514,395),(523,394),(550,496),(548,508),(527,507)],
 [(649,406),(657,405),(665,494),(665,507),(639,506),(641,478)]],
 "female": [
 [(118,151),(127,158),(185,222),(189,240),(154,241)],
 [(284,24),(346,17),(350,39),(326,39),(285,33)],
 [(534,151),(541,155),(585,224),(586,242),(563,242)],
 [(594,39),(651,39),(650,55),(620,54),(618,65),(594,64)],
 [(118,387),(124,385),(148,489),(147,506),(120,507)],
 [(325,388),(333,387),(357,498),(356,508),(335,509)],
 [(503,402),(510,404),(550,490),(549,506),(528,508)],
 [(677,406),(683,405),(729,493),(727,507),(705,507)]],
}

for gender, polygons in zones.items():
    original = Image.open(art / f"{gender}-body.webp").convert("RGBA")
    mask = Image.new("L",original.size,0)
    draw = ImageDraw.Draw(mask)
    for points in polygons:
        draw.polygon(points,fill=255)
    alpha = original.getchannel("A")
    for kind, selection in [("golfer", ImageChops.invert(mask)), ("club",mask)]:
        atlas = original.copy()
        atlas.putalpha(ImageChops.multiply(alpha,selection))
        atlas.save(art / f"{gender}-{kind}.webp",lossless=True,method=6)
