#!/usr/bin/env python3
"""Slice the approved golfer ZIP unpacked to a directory. Requires Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageChops
import sys

source = Path(sys.argv[1])
out = Path(__file__).resolve().parent.parent / "art" / "avatars"
out.mkdir(parents=True, exist_ok=True)
skin_rects = {
"male": [
 [(232,68,288,117),(217,157,267,273)],
 [(233,88,276,140),(113,51,219,161)],
 [(207,94,250,141),(189,157,263,274)],
 [(184,46,249,96),(234,57,278,100)],
 [(202,52,260,107),(153,143,200,246),(233,163,289,239)],
 [(180,32,232,93),(122,72,176,168),(253,126,317,230)],
 [(211,73,270,126),(162,142,222,261),(235,164,267,248)],
 [(202,53,253,111),(137,128,186,254),(237,32,290,153)]],
"female": [
 [(218,58,286,113),(204,146,263,275)],
 [(211,70,274,124),(127,30,238,152)],
 [(215,72,271,127),(200,145,272,272)],
 [(204,44,258,87),(159,47,208,110)],
 [(202,45,256,102),(182,143,280,228)],
 [(178,35,233,88),(202,69,281,158),(237,153,279,202)],
 [(212,62,263,115),(173,143,246,273)],
 [(210,69,252,129),(172,132,200,266),(242,53,283,147)]],
}
# Register the two soles and the actual club head, in each original 443px cell.
x_anchor = {"male":[198,193,190,230,210,194,205,219],
            "female":[187,183,187,236,207,192,201,207]}
y_anchor = {"male":[419,424,421,417,423,422,424,424],
            "female":[428,430,427,424,429,430,429,430]}
align_x = {"male":{0:362,2:333},"female":{0:353,2:334}}
def pass_band(k, lower, width):
    return int(255*max(0,min(1,(k-lower)/width)))

def chroma(r,g,b,a,c):
    return ImageChops.multiply(ImageChops.subtract(r,g).point(lambda k: pass_band(k,a,25)),
                               ImageChops.subtract(g,b).point(lambda k: pass_band(k,c,18)))

for gender in ("male","female"):
    sheet=Image.open(source/"golfer-art-preview"/f"{gender.title()}-Swing-and-Reactions.png").convert("RGBA")
    atlas=Image.new("RGBA",(800,520))
    masks=Image.new("RGB",atlas.size)
    for i in range(8):
        x,y=(i%4)*443,(i//4)*443
        r,g,b,a=sheet.crop((x,y,x+443,y+443)).split()
        # Female sheet has translucent paper outside the figure. Clear it while keeping fine edges.
        floor=139 if gender=="female" else 18
        alpha=a.point(lambda k: pass_band(k,floor,246-floor))
        sel=Image.new("L",(443,443))
        for rect in skin_rects[gender][i]: ImageDraw.Draw(sel).rectangle(rect,fill=255)
        zone=sel.filter(ImageFilter.GaussianBlur(5))
        skin=ImageChops.multiply(ImageChops.multiply(chroma(r,g,b,7,3),zone),a.point(lambda k: pass_band(k,floor,50)))
        sprite=Image.merge("RGBA",(r,g,b,alpha))
        mask=skin.convert("RGB")
        # Put both address and impact club heads on the shared ball at (141,235).
        # The other poses stay registered at the feet.
        anchor=align_x[gender].get(i)
        left=round(173-(anchor if anchor is not None else x_anchor[gender][i]+160)*.53)
        top=round(239-y_anchor[gender][i]*.53)
        cell=Image.new("RGBA",(200,260))
        cellmask=Image.new("RGB",cell.size)
        new_size=(235,235)
        cell.paste(sprite.resize(new_size,Image.Resampling.LANCZOS),(left,top))
        cellmask.paste(mask.resize(new_size,Image.Resampling.LANCZOS),(left,top))
        atlas.paste(cell,(i%4*200,i//4*260))
        masks.paste(cellmask,(i%4*200,i//4*260))
    atlas.save(out/f"{gender}-body.webp",lossless=True,method=6)
    masks.save(out/f"{gender}-body-skin.webp",lossless=True,method=6)
    for shade,path in (("classic",source/"golfer-close-up"),("deep",source/"golfer-close-up"/"black-golfers")):
        p=Image.open(path/f"{gender}-premade.png").convert("RGB")
        overlay=Image.open(path/f"{gender}-selfie-overlay.png").convert("RGBA")
        mask=Image.open(path/f"{gender}-face-mask.png").convert("L")
        print(gender,shade,"opening",mask.point(lambda k:255 if k>128 else 0).getbbox())
        r,g,b=p.split()
        zone=Image.new("L",p.size)
        ImageDraw.Draw(zone).polygon([(418,239),(473,189),(642,181),(737,274),(736,500),(786,563),(659,662),(552,635),(419,534),(394,338)],fill=255)
        # Restrict chrome/plains of the cap, hair and shirt to their unmodified source colors.
        skin=ImageChops.multiply(zone.filter(ImageFilter.GaussianBlur(8)),chroma(r,g,b,10,7))
        for typ,img in (("premade",p),("overlay",overlay),("opening",mask.convert("RGB")),("skin",skin.convert("RGB"))):
            img.thumbnail((792,528),Image.Resampling.LANCZOS)
            img.save(out/f"{gender}-{shade}-{typ}.webp",lossless=typ in ("opening","skin"),quality=86,method=6)
for i,filename in enumerate(["01-Selfie-Crop-Guide.png","02-Inked-Face-Example.png","03-Finished-Golfer-Example.png"]):
    im=Image.open(source/"golfer-portrait-reference"/filename)
    im.thumbnail((320,320),Image.Resampling.LANCZOS)
    im.save(out/f"example-{i}.webp",quality=84,method=6)
