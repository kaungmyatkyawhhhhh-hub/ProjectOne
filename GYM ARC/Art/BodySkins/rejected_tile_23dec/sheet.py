from PIL import Image
W=Image.new('RGB',(2100,700))
for i,k in enumerate(('Inferno','Frostbite','BlackMarble')): W.paste(Image.open(f'out/{k}_Tile_color.png').resize((690,690)),(i*700,0))
W.save('out/_sheet.jpg')
