CreateVector2D=function(x,y) return {x=x,y=y,GetXY=function(s) return s.x,s.y end} end
YW,YH=2807,1871
C_Map0={GetWorldPosFromMapPos=function(m,v) return 1,CreateVector2D(5000-v.y*YH,3000-v.x*YW) end,GetMapPosFromWorldPos=function(c,v,m) return m,CreateVector2D((3000-v.y)/YW,(5000-v.x)/YH) end,
 GetPlayerMapPosition=function() return CreateVector2D(PX/100,PY/100) end,GetBestMapForUnit=function() return HY end,GetMapInfo=function(i) return i==HY and {name="Mount Hyjal",mapType=3} or nil end}
for k,v in pairs(C_Map0) do C_Map[k]=v end
PX,PY=66.7,55.1 UnitPosition=function() return 5000-PY/100*YH,3000-PX/100*YW,0,1 end GetCVarBool=function() return false end GetPlayerFacing=function() return 0 end C_Minimap={GetViewRadius=function() return 230 end}
canvas=CreateFrame("Frame",nil,UIParent) canvas:SetSize(1002,668) WorldMapFrame=CreateFrame("Frame",nil,UIParent) WorldMapFrame:SetSize(1002,668) WorldMapFrame:SetPoint("CENTER") WorldMapFrame.GetCanvas=function() return canvas end WorldMapFrame.GetMapID=function() return SHOWN end WorldMapFrame.GetCanvasScale=function() return 1 end
sent={} C_ChatInfo={RegisterAddonMessagePrefix=function() end,SendAddonMessage=function(p,t,c) assert(#t<=255 and #p<=16) sent[#sent+1]={t,c} end}
IsInGuild=function() return true end IsInGroup=function() return false end IsInRaid=function() return false end IsInInstance=function() return false end time=function() return 1000000+now end
strsplit=function(d,s) local o={} for w in (s..d):gmatch("([^"..d.."]*)"..d) do o[#o+1]=w end return unpack(o) end
GetLootSourceInfo=function() return GUID end

SIDE="Alliance" UnitFactionGroup=function() return SIDE,SIDE end

UnitOnTaxi=function() return TAXI end GetRealZoneText=function(i) return i==209 and "Zul'Farrak" or i==33 and "Shadowfang Keep" or "" end GetInstanceInfo=function() return "Dungeon","party",1,"",5,0,false,INST end
date=date or function(f) if f=="*t" then return {year=2027,month=5,day=20} end return f=="%Y" and "2027" or "30 Dec" end
