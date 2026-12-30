import os
os.makedirs('assets', exist_ok=True)
from PIL import Image, ImageDraw, ImageFilter
import math

def eth_logo(size=1024, pad_ring=True):
    S=size*2
    im=Image.new("RGBA",(S,S),(0,0,0,0)); d=ImageDraw.Draw(im)
    cx=cy=S/2
    # glow ring
    if pad_ring:
        ring=Image.new("RGBA",(S,S),(0,0,0,0)); rd=ImageDraw.Draw(ring)
        r=S*0.40
        rd.ellipse([cx-r,cy-r,cx+r,cy+r],outline=(179,102,255,255),width=int(S*0.025))
        ring=ring.filter(ImageFilter.GaussianBlur(S*0.012))
        im.alpha_composite(ring)
        rd=ImageDraw.Draw(im); rd.ellipse([cx-r,cy-r,cx+r,cy+r],outline=(200,150,255,255),width=int(S*0.012))
    # ETH diamond
    w=S*0.20; topy=cy-S*0.27; midy=cy+S*0.02; boty=cy+S*0.30; splity=cy-S*0.02
    light=(214,180,255,255); dark=(150,90,220,255); mid=(179,120,240,255)
    # upper
    d.polygon([(cx,topy),(cx-w,splity),(cx,midy)],fill=light)
    d.polygon([(cx,topy),(cx+w,splity),(cx,midy)],fill=mid)
    # lower
    d.polygon([(cx,midy+ S*0.0),(cx-w,splity),(cx,boty)],fill=mid)
    d.polygon([(cx,midy),(cx+w,splity),(cx,boty)],fill=dark)
    return im.resize((size,size),Image.LANCZOS)

logo=eth_logo(1024)
logo.save("assets/eth_logo.png")

# App icon: black rounded bg with glowing ETH
IC=1024
icon=Image.new("RGBA",(IC,IC),(0,0,0,0)); d=ImageDraw.Draw(icon)
d.rounded_rectangle([0,0,IC,IC],radius=int(IC*0.22),fill=(10,8,20,255))
# radial purple glow
glow=Image.new("RGBA",(IC,IC),(0,0,0,0)); gd=ImageDraw.Draw(glow)
gd.ellipse([IC*0.15,IC*0.15,IC*0.85,IC*0.85],fill=(120,50,200,180))
glow=glow.filter(ImageFilter.GaussianBlur(IC*0.10))
icon.alpha_composite(glow)
lg=eth_logo(int(IC*0.72)).copy()
icon.alpha_composite(lg,(int(IC*0.14),int(IC*0.14)))
# clip to rounded
mask=Image.new("L",(IC,IC),0); ImageDraw.Draw(mask).rounded_rectangle([0,0,IC,IC],radius=int(IC*0.22),fill=255)
icon.putalpha(mask)
icon.save("assets/icon.png")
print("assets ok")
