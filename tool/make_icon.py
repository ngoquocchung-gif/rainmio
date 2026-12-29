"""Draws the launcher icon and the Google Play graphics. Needs numpy + pillow."""
import os,random
from PIL import Image,ImageDraw,ImageFilter,ImageChops,ImageFont
B=os.path.join(os.path.dirname(__file__),'..');S=1728
def bg(w,h,a=(43,55,118),b=(11,16,34)):
    g=Image.new('RGB',(1,h));[g.putpixel((0,y),tuple(int(a[i]+(b[i]-a[i])*y/h) for i in range(3))) for y in range(h)];return g.resize((w,h)).convert('RGBA')
def mark(s):
    """crescent moon with three drops, centred in the adaptive-icon safe zone"""
    im=Image.new('RGBA',(s,s));m=Image.new('L',(s,s));d=ImageDraw.Draw(m);u=s/108
    d.ellipse([33*u,27*u,71*u,65*u],fill=255);c=Image.new('L',(s,s));ImageDraw.Draw(c).ellipse([46*u,20*u,80*u,54*u],fill=255);m=ImageChops.subtract(m,c)
    im.paste((255,201,139,255),mask=m);d=ImageDraw.Draw(im)
    for x,y,k in ((42,70,1),(54,75,1),(66,70,1)):
        r=3*u*k;x*=u;y*=u;d.ellipse([x-r,y-r,x+r,y+r],fill=(143,196,255,255));d.polygon([(x-r*.93,y-r*.4),(x+r*.93,y-r*.4),(x,y-r*2.6)],fill=(143,196,255,255))
    return im
if __name__=='__main__':
    m=mark(S);g=bg(S,S);full=g.copy();full.alpha_composite(m);crop=full.crop([S//6]*2+[S*5//6]*2)
    for n,k in (('mdpi',1),('hdpi',1.5),('xhdpi',2),('xxhdpi',3),('xxxhdpi',4)):
        p=f'{B}/android/app/src/main/res/mipmap-{n}/';os.makedirs(p,exist_ok=True);z=int(108*k)
        m.resize((z,z),3).save(p+'ic_launcher_foreground.png');g.resize((z,z)).convert('RGB').save(p+'ic_launcher_background.png')
        q=int(48*k);a=Image.new('L',(q*4,q*4));ImageDraw.Draw(a).rounded_rectangle([0,0,q*4-1,q*4-1],q,fill=255);i=crop.resize((q,q),3);i.putalpha(a.resize((q,q),3));i.save(p+'ic_launcher.png')
    crop.resize((512,512),3).convert('RGB').save(f'{B}/store/icon-512.png')
    f=bg(1024,500);d=ImageDraw.Draw(f);random.seed(3)
    for _ in range(90): x,y,r=random.random()*1024,random.random()*330,random.random()*1.3+.4;d.ellipse([x-r,y-r,x+r,y+r],fill=(255,255,255,130))
    f.alpha_composite(m.resize((620,620),3),(-40,-60))
    font=lambda z,w: ImageFont.truetype(f'/usr/share/fonts/truetype/dejavu/DejaVuSans{w}.ttf',z)
    d.text((455,165),'Rainmio',font=font(92,'-Bold'),fill='white');d.text((460,285),'Sleep sounds of the world',font=font(34,''),fill=(200,208,235))
    f.convert('RGB').save(f'{B}/store/feature-1024x500.png')
