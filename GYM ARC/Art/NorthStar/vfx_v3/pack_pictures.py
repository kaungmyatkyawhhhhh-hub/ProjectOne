from PIL import Image,ImageDraw
import os;os.chdir(os.path.dirname(os.path.abspath(__file__)))
def sheet(fs,cols,out,s=420):
    n=len(fs);r=-(-n//cols);c=Image.new('RGB',(cols*s,r*s),(30,30,30));d=ImageDraw.Draw(c)
    for i,(t,f) in enumerate(fs):
        c.paste(Image.open(f).convert('RGB').resize((s,s),Image.LANCZOS),(i%cols*s,i//cols*s));d.text((i%cols*s+8,i//cols*s+8),t,fill=(255,255,0))
    c.save(out)
g='gate/';m='mesh/polaris_v3_'
sheet([('front',m+'front.png'),('back',m+'back.png'),('side',m+'side.png'),('three quarter',m+'three_quarter.png'),('grey',g+'grey_three_quarter.png'),('hub',g+'close_hub.png'),('ring',g+'close_ring.png'),('shard',g+'close_shard.png')],4,g+'look_v3.png')
sheet([('OLD play',g+'v2_play.png'),('OLD near',g+'v2_near.png'),('OLD phone',g+'v2_phone.png'),('NEW play',g+'v3_play.png'),('NEW near',g+'v3_near.png'),('NEW phone',g+'v3_phone.png')],3,g+'old_vs_new.png',480)
