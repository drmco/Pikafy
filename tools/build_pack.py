from pathlib import Path
from PIL import Image, ImageDraw
import json, random, shutil, zipfile

ROOT=Path("build/Dark Fantasy")
if ROOT.exists(): shutil.rmtree(ROOT)
(ROOT/"textures/blocks").mkdir(parents=True)

PALETTES={
"stone":[(29,30,35),(48,47,53),(68,65,69),(88,81,78)],
"dirt":[(35,27,25),(53,39,33),(75,53,42),(91,67,51)],
"grass":[(28,39,34),(42,57,44),(62,75,49),(78,83,52)],
"wood":[(34,25,23),(54,38,31),(76,52,39),(100,72,51)],
"leaves":[(21,34,29),(29,48,37),(43,60,43),(60,68,47)],
"sand":[(78,68,56),(101,88,69),(121,105,81),(139,122,96)],
"ore":[(37,39,44),(58,58,62),(75,67,59),(91,79,67)],
"nether":[(38,22,25),(69,31,34),(105,43,42),(143,62,51)],
"end":[(30,27,39),(50,43,65),(76,65,91),(112,93,124)]}
B={}
def add(kind,names):
 for n in names.split(): B[n]=kind
add("stone","stone cobblestone stonebrick stone_bricks mossy_cobblestone mossy_stone_bricks deepslate cobbled_deepslate deepslate_bricks deepslate_tiles andesite diorite granite tuff gravel clay basalt polished_basalt blackstone polished_blackstone")
add("dirt","dirt coarse_dirt podzol mycelium farmland farmland_dry mud rooted_dirt")
add("grass","grass_top grass_side grass_side_carried")
add("sand","sand sandstone sandstone_top red_sandstone")
add("nether","red_sand netherrack nether_brick soul_sand soul_soil glowstone crimson_planks")
add("wood","oak_planks spruce_planks birch_planks jungle_planks acacia_planks dark_oak_planks mangrove_planks cherry_planks warped_planks oak_log oak_log_top spruce_log spruce_log_top birch_log birch_log_top dark_oak_log dark_oak_log_top")
add("leaves","oak_leaves spruce_leaves birch_leaves jungle_leaves acacia_leaves dark_oak_leaves mangrove_leaves azalea_leaves flowering_azalea_leaves")
add("ore","coal_ore iron_ore gold_ore diamond_ore redstone_ore lapis_ore emerald_ore copper_ore deepslate_coal_ore deepslate_iron_ore deepslate_gold_ore deepslate_diamond_ore deepslate_redstone_ore deepslate_lapis_ore deepslate_emerald_ore deepslate_copper_ore")
add("end","end_stone purpur_block purpur_pillar obsidian crying_obsidian")

def texture(name,kind):
 rng=random.Random(name); colors=PALETTES[kind]
 im=Image.new("RGBA",(16,16)); px=im.load()
 for y in range(16):
  for x in range(16):
   c=colors[rng.choices(range(4),weights=[5,5,3,1])[0]]
   n=rng.randint(-5,5)
   px[x,y]=tuple(max(0,min(255,v+n)) for v in c)+(255,)
 d=ImageDraw.Draw(im)
 if name.endswith("_ore") or name.startswith("deepslate_") and name.endswith("_ore"):
  ore=(151,105,61,255)
  if "diamond" in name: ore=(76,160,166,255)
  elif "emerald" in name: ore=(72,135,91,255)
  elif "redstone" in name: ore=(151,53,49,255)
  elif "lapis" in name: ore=(61,87,149,255)
  for _ in range(7):
   x,y=rng.randrange(1,15),rng.randrange(1,15); d.point((x,y),fill=ore)
   if rng.random()<.5: d.point((min(15,x+1),y),fill=ore)
 elif "leaves" in name:
  for _ in range(14): d.point((rng.randrange(16),rng.randrange(16)),fill=(13,25,22,255))
 elif "planks" in name or "log" in name:
  for y in (3,8,13): d.line((0,y,15,y),fill=(22,18,18,255))
 elif "grass" in name:
  d.line((0,12,15,12),fill=(27,35,29,255))
 elif "cobble" in name or "brick" in name:
  for y in (5,11): d.line((0,y,15,y),fill=(22,23,27,255))
 return im

for name,kind in B.items():
 texture(name,kind).save(ROOT/f"textures/blocks/{name}.png")

icon=Image.new("RGBA",(64,64),(16,17,22,255)); d=ImageDraw.Draw(icon)
d.ellipse((35,5,56,26),fill=(177,169,143,255)); d.ellipse((41,2,59,21),fill=(16,17,22,255))
d.polygon([(0,48),(12,33),(19,44),(31,28),(42,47),(53,36),(64,48),(64,64),(0,64)],fill=(39,38,43,255))
d.rectangle((0,53,64,64),fill=(25,25,30,255)); icon.save(ROOT/"pack_icon.png")
manifest={"format_version":2,"header":{"name":"Dark Fantasy","description":"A gloomy 16x dark fantasy visual overhaul for Minecraft Bedrock.","uuid":"4d4a7f18-6f11-4a62-8a41-79a6a3d2f190","version":[1,0,0],"min_engine_version":[1,20,0]},"modules":[{"type":"resources","uuid":"c5d6f4a1-2e87-4e33-9c6b-8e5d7a1f2043","version":[1,0,0]}]}
(ROOT/"manifest.json").write_text(json.dumps(manifest,indent=2),encoding="utf-8")
(ROOT/"README.txt").write_text("DARK FANTASY | Minecraft Bedrock Resource Pack\n16x16 textures. Visual-only: no gameplay changes, commands, structures, or custom spawn.\nImport this .mcpack by opening it with Minecraft. Enable it in Resource Packs.\nSelected common terrain, stone, wood, foliage, ore, Nether and End textures are overridden; unlisted textures remain vanilla.\n",encoding="utf-8")
out=Path("Dark-Fantasy.mcpack")
with zipfile.ZipFile(out,"w",zipfile.ZIP_DEFLATED) as z:
 for p in ROOT.rglob("*"):
  if p.is_file(): z.write(p,p.relative_to(ROOT).as_posix())
print(f"Built {out} ({out.stat().st_size} bytes)")
