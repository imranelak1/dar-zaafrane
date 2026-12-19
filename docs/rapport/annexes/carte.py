"""Produit figures/reseau.tex à partir du fichier routes.dart du projet.
Usage depuis la racine du rapport : python3 annexes/carte.py chemin/vers/lib/data/routes.dart
"""
from pathlib import Path
import re
import sys

src = Path(sys.argv[1]).read_text(encoding="utf8")
def points(s):
    return [(float(lat), float(lon)) for lat, lon in re.findall(
        r"LatLng\(([\d.]+),\s*(-?[\d.]+)\)", s)]

allpts = points(src)
lat0 = min(p[0] for p in allpts)
lon0 = min(p[1] for p in allpts)
def proj(p):
    lat,lon = p
    # Approximation locale à la latitude de Marrakech. 1 mm pour 40 m.
    return f"({9+(lon-lon0)*94700/40:.2f},{6.5+(lat-lat0)*111000/40:.2f})"

sections = {key:points(data) for key, data in re.findall(
    r"'([a-z]+>\d+)':\s*\[(.*?)\]",src,re.S)}
assert len(sections) == 42 and len(allpts) > 500
labels = ["Majorelle","Médina","Guéliz","Hivernage","Daoudiate","Kasbah"]
restos = ["Riad Zaafrane","Beyrouth Mezze","Anatolia Grill","Sfax Street Food",
          "Pâtisserie Al Andalous","Kalimera","Jardin d’Atlas"]
fig = [r"""% Figure vectorielle. Origine des tracés : OSRM et OpenStreetMap.
\begin{tikzpicture}[schema]
\path[use as bounding box] (0,0) rectangle(168,115);
\fill[Brume](0,0)rectangle(104,115);
\begin{scope}[line cap=round,line join=round]
"""]
for key in [k for k in sections if k != "beyrouth>0"]+["beyrouth>0"]:
    path = "--".join(map(proj,sections[key]))
    style = "draw=Maj!35,line width=.83pt"
    if key == "beyrouth>0":
        fig.append(r"\draw[white,line width=4pt] "+path+";")
        style = "draw=Maj,line width=2.15pt"
    fig.append(f"% {key}\n"+r"\draw["+style+"] "+path+";")
fig.append(r"""\end{scope}
\tikzset{quartier/.style={font=\sffamily\bfseries\fontsize{8.6}{11}\selectfont,text=Vert,fill=Brume,inner sep=1pt},
lieu/.style={circle,fill=Nuit,font=\sffamily\bfseries\fontsize{8.4}{10}\selectfont,
minimum size=5mm,inner sep=0pt,text=white,draw=white,line width=.55pt}}
\draw[Encre,-{Stealth[length=2mm]}](9,96)--(9,105);
\node at(9,108){\textbf{N}};
\draw[Encre,line width=.8pt](7,8)--(7,6)--(32,6)--(32,8);
\node[above] at(19.5,8){1~km};
""")
for j,lab in enumerate(labels):
    a=proj(allpts[j])
    fields=["anchor=south west,xshift=1mm,yshift=1mm",
            "anchor=north east,xshift=-.7mm,yshift=-1.7mm",
            "anchor=east,xshift=-2mm",
            "anchor=north,yshift=-2.3mm",
            "anchor=west,xshift=2.5mm",
            "anchor=west,xshift=2.5mm"][j]
    fig.append(r"\filldraw[fill=Vert,draw=white,line width=.75pt]"+a+r" circle(1.65mm);")
    fig.append(r"\node[quartier,"+fields+"] at"+a+"{"+lab+"};")
fig.append(r"\node[anchor=west,text=Maj,font=\sffamily\bfseries\small] at(108,109){Restaurants};")
for j,lab in enumerate(restos,1):
    a=proj(allpts[j+5])
    y=round(107-j*8.8,1)
    style = "lieu,fill=Or,text=Encre" if j==2 else "lieu"
    fig.append(r"\node["+style+"] at"+a+"{"+str(j)+"};")
    fig.append(r"\node["+style+f"] at(112,{y})"+"{"+str(j)+"};")
    fig.append(r"\node[anchor=west] at"+f"(116,{y})"+"{"+lab+"};")
fig.append(r"""\draw[Filet](109,39)--(168,39);
\fill[Vert](112,32) circle(1.6mm);
\node[anchor=west] at(116,32){Quartier livré};
\draw[Maj!35,line width=1.05pt](109,23)--(115,23);
\node[anchor=west] at(116,23){Autres trajets};
\draw[Maj,line width=2.3pt](109,14)--(115,14);
\node[anchor=west,text=Maj] at(116,14){\textbf{Course étudiée}};
\node[anchor=west,text=Gris] at(116,7){Beyrouth vers Majorelle};
\end{tikzpicture}""")
Path('figures/reseau.tex').write_text('\n'.join(fig)+'\n', encoding='utf8')
