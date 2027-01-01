src=open('/home/claude/t/run.py').read(); exec(src[:src.index('import json,math')])
X=L.execute;E=L.eval; X(open('/home/claude/t/mock2.lua').read())
X('fire("ADDON_LOADED","PayDirt") fire("PLAYER_LOGIN") PayDirtDB.toured=true SIDE="Horde" lvl=7 prof={{"Mining",12,186}} Auctionator=nil ns.Toggle()'); shot('/tmp/taz.png')
import itertools
for s in ('Horde','Alliance'):
    for l in (1,5,8,12,16,20,25,30): X('SIDE="%s" lvl=%d prof={}'%(s,l)); print(s,l,[e.spot.name+'/'+e.spot.zone for e in list(E('ns.Rank()').values())][:5],len(list(E('ns.Rank()').values())))
# text that is cut off in a row
fn=font('Interface\\AddOns\\PayDirt\\Fonts\\Heading.ttf',18); fb=font('Interface\\AddOns\\PayDirt\\Fonts\\Body.ttf',14); fw=font('Interface\\AddOns\\PayDirt\\Fonts\\Heading.ttf',14)
for s in E('ns.spots').values():
    a,b,c=fn.getlength(s.name)/SC,fb.getlength(s.zone+'  '+s.loot)/SC,fw.getlength(s.name)/SC
    if a>262 or b>262 or c>126: print('wide',s.id,round(a),round(b),round(c))
from PIL import Image
i=Image.new('RGB',(1240,700),(70,60,50)); i.paste(Image.open('/tmp/taz.png').convert('RGB').resize((620,580)),(0,0)); i.paste(Image.open('/tmp/prices.png').convert('RGB').resize((620,580)),(620,0)); k=Image.open('/tmp/compass.png').convert('RGBA'); i.paste(k,(20,590),k); i.save('/tmp/look.png')
