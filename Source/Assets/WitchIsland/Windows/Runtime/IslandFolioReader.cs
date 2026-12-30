using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;
using static UnityEngine.Mathf;
using Entry=IslandFolioShelf.Entry;

public sealed partial class IslandFolio {
    const float Column=773;
    sealed class PrintedLine {
        internal string value;
        internal bool accent,dot,hang,starts;
        internal float advance,gap;
    }
    List<List<PrintedLine>> pagination=new();
    readonly Text[] typeRows=new Text[18];
    readonly RawImage[] bullets=new RawImage[18];
    CanvasGroup reader,likeness,initial,rubric,frontispiece,article,itemName;
    Text authorInitial,authorSecond,authorRest,sectionTitle,numeral,recordTitle,itemFirst,itemRest;
    RawImage specimen,blankLeaf;
    IslandFolioOval portrait;
    internal int LeafIndex{get;private set;}
    internal int LeafCount=>pagination.Count;
    internal int Items=>page==Maps?atlas.pages.Length:page==Options?2:Shelf.Entries(page).Count;

    void BuildReader(Transform parent){
        reader=Panel(parent,"Catalogue");
        var spread=reader.transform;

        // Single mounted print on the verso. Its signed impression is
        // smaller on the evidence plate and carries no portrait lettering.
        likeness=Panel(spread,"Mounted print",478,535,928,928);
        var left=likeness.transform;
        Print(left,"Cameo",464,464,928,928);
        portrait=Box(left,"Portrait",464,464,672,672).gameObject.AddComponent<IslandFolioOval>();
        portrait.raycastTarget=false;
        blankLeaf=Print(left,"Quill",459,472,394,255,With(Paper,.22f));
        specimen=Print(left,"Diamond",464,464,601,601);
        initial=Panel(left,"Signature",464,464,928,928);
        var name=initial.transform;
        Print(name,"Initial",181,729,271,271);
        authorInitial=Type(name,"",181,729,148,156,119,Chalk,TextAnchor.MiddleCenter,true);
        authorSecond=Type(name,"",282,752,111,105,69,Chalk,TextAnchor.MiddleCenter,true);
        authorRest=Type(name,"",384,740,170,137,98,Chalk,TextAnchor.MiddleCenter,true);

        // Rubric on the facing page of an exhibit. The initial is printed
        // over a faint lozenge, in the same ink as its description.
        itemName=Panel(spread,"Exhibit name");
        var ep=itemName.transform;
        Print(ep,"Initial",1122,126,186,186,With(Ink,.12f));
        StrokeLine(ep,1463,186,711,With(Ink,.55f),9);
        itemFirst=Type(ep,"",1122,127,121,120,89,Ink);
        itemRest=Type(ep,"",1497,145,641,91,56,Ink,TextAnchor.MiddleLeft);

        rubric=Panel(spread,"Regulation");
        var ro=rubric.transform;
        Type(ro,"规定",478,306,690,150,104,Ink);
        Print(ro,"Drill",478,504,733,263);
        numeral=Type(ro,"",478,499,273,138,103,Ink);
        sectionTitle=Type(ro,"",478,691,788,115,68,Ink);
        Rule(ro,478,783,472,.94f);

        frontispiece=Panel(spread,"Record");
        recordTitle=Type(frontispiece.transform,"",478,479,767,153,87,Ink);
        Rule(frontispiece.transform,478,588,429,.96f);

        article=Panel(spread,"Reading");
        var p=article.transform;
        for(int i=0;i<typeRows.Length;i++){
            var t=typeRows[i]=Type(p,"",1432,0,Column,70,38,Ink,TextAnchor.MiddleLeft);
            t.name="Body";
            bullets[i]=Print(p,"Heading",1076,0,16,16,Ink);
        }
    }
    Texture2D Artwork(Entry e)=>e.image?e.image:string.IsNullOrWhiteSpace(e.portrait)?null:Plate(e.portrait);
    static Rect WindowOf(Texture2D art){
        float sx=Min(1,(float)art.height/art.width),sy=Min(1,(float)art.width/art.height);
        return new Rect((1-sx)*.5f,(1-sy)*.5f,sx,sy);
    }
    internal void PickLeaf(int value){
        if(!Accepting||modal!=Modal.None||value<0||value>=Items||value==Current&&(page==Maps||page==Options||LeafIndex==0))return;
        SwitchLeaf(value,0,value<Current);
    }
    void SwitchLeaf(int value,int index,bool back){
        bool leafTurn=Capture(true);
        NewContext();backwards=back;
        chosen[page]=value;
        travel=leafTurn?0:1;
        if(page==Maps)ShowSheet();
        else if(page==Options)OpenSettings();
        else{
            LeafIndex=index;OpenArticle(true);
        }
        Unbind(leafTurn);
    }
    // Q/E advance the bound sequence. Continuations are physical pages;
    // on a backwards turn the last sheet of the preceding entry comes first.
    internal void Browse(int delta){
        if(!Accepting||modal!=Modal.None||Items==0||delta==0)return;
        delta=delta<0?-1:1;
        if(page==Maps||page==Options){
            if(Items>1)SwitchLeaf((Current+delta+Items)%Items,0,delta<0);
            return;
        }
        int desired=LeafIndex+delta;
        if(desired>=0&&desired<LeafCount)SwitchLeaf(Current,desired,delta<0);
        else if(Items>1)SwitchLeaf((Current+delta+Items)%Items,delta<0?int.MaxValue:0,delta<0);
        else if(LeafCount>1)SwitchLeaf(Current,delta<0?LeafCount-1:0,delta<0);
    }
    // Full-width manuscript composition. Prefer a comma over a broken
    // phrase, keep closing punctuation with the previous line, and balance
    // the length of continuations. This is independent of desktop DPI.
    static IEnumerable<string> Typeset(string row,int columns){
        const string previous="】》」”’，。！？：、；）)…％～";
        const string following="【《「“‘（(";
        const string ends="。！？；，：、";
        int n=row.Length;
        if(n<=columns){yield return row;yield break;}
        var next=new int[n];
        var costs=new float[n+1];
        for(int start=n-1;start>=0;start--){
            costs[start]=float.PositiveInfinity;
            float total=0;
            int bracket=-1;
            for(int j=start;j<n;j++){
                char c=row[j];
                if(c=='【')bracket=j;
                if(c=='】')bracket=-1;
                total+=c==' '?.33f:c>='0'&&c<='9'?.65f:1;
                if(total>columns)break;
                int k=j+1;
                if(k<n&&(char.IsLowSurrogate(row[k])||previous.Contains(row[k])||following.Contains(c)))continue;
                float space=columns-total;
                float cost=260+space*space*(k==n?.36f:.97f)+costs[k];
                if(k<n){
                    if(ends.Contains(c))cost-=49;
                    if(bracket>=0&&row.IndexOf('】',k)-bracket<12)cost+=172;
                    if(char.IsDigit(c)&&(char.IsDigit(row[k])||"时日点名人天".Contains(row[k])))cost+=195;
                }else if(total<5&&start!=0)cost+=161;
                if(cost<costs[start]){costs[start]=cost;next[start]=k;}
            }
            if(next[start]<=start){
                next[start]=Min(start+columns,n);costs[start]=999+costs[next[start]];
            }
        }
        for(int i=0;i<n;i=next[i])yield return row.Substring(i,next[i]-i);
    }
    int indexedPage=-1,indexedRevision=-1;
    readonly List<List<List<PrintedLine>>> sections=new();
    // Paginate a complete section at a time. Break at paragraph boundaries
    // where possible. A subsection title needs at least one following line.
    List<List<PrintedLine>> Compose(string raw){
        var pages=new List<List<PrintedLine>>();
        bool personal=page==People;
        bool notes=page==Notes;
        int columns=20;
        var lines=new List<PrintedLine>();
        float gap=0;
        foreach(string full in (raw??"").Replace("\r","").Split('\n')){
            string row=full.Trim();
            if(row.Length==0){gap=personal?52:notes?47:32;continue;}
            bool dot=row[0]=='◦';
            bool lead=row.Length>=2&&((row[0]=='【'&&row[^1]=='】'&&row.IndexOf('】')==row.Length-1)
                ||row.Length<=18&&char.IsDigit(row[0])&&row.Contains(":")&&row.Contains("～"));
            if(dot)row=row.Substring(1).TrimStart();
            int count=0;
            foreach(var text in Typeset(row,columns-(dot?1:0))){
                lines.Add(new PrintedLine {value=text,dot=dot&&count==0,hang=dot,accent=lead,
                    advance=personal?62:notes?61:lead?59:54,gap=count==0?gap:0,starts=count==0});
                ++count;
            }
            gap=0;
        }
        int n=lines.Count;
        float available=page==Evidence?748:948;
        var cost=new float[n+1];
        var next=new int[n];
        for(int first=n-1;first>=0;first--){
            cost[first]=float.PositiveInfinity;
            float used=0;
            for(int end=first;end<n;end++){
                PrintedLine item=lines[end];
                used+=item.advance+(end>first?item.gap:0);
                if(used>available||end-first>=typeRows.Length)break;
                int k=end+1;
                float left=(available-used)/available;
                float penalty=2.3f+left*left;
                if(k<n){
                    if(item.accent)penalty+=10;
                    if(!lines[k].starts)penalty+=6.1f;
                    else if(!lines[k].accent&&lines[k].gap==0)penalty+=1.78f;
                    if(n-k<3)penalty+=1.75f;
                }
                float total=penalty+cost[k];
                if(total<cost[first]){cost[first]=total;next[first]=k;}
            }
        }
        for(int offset=0;offset<n;offset=next[offset]){
            var sheet=lines.GetRange(offset,next[offset]-offset);
            sheet[0].gap=0;
            pages.Add(sheet);
        }
        if(pages.Count==0)pages.Add(new List<PrintedLine>());
        return pages;
    }
    void ComposeBook(IReadOnlyList<Entry> list){
        if(indexedPage==page&&indexedRevision==revision)return;
        sections.Clear();
        for(int i=0;i<list.Count;i++)sections.Add(Compose(list[i].body));
        indexedPage=page;indexedRevision=revision;
    }
    void TypesetLeaf(){
        var group=pagination[LeafIndex];
        float used=0;
        foreach(var a in group)used+=a.advance+a.gap;
        float extra=page==Rules?Clamp((934-used)/Max(1,group.Count),0,6):0;
        float cursor=page switch{People=>169,Notes=>135,Evidence=>291,_=>99};
        cursor=Min(cursor,1037-used-extra*group.Count);
        for(int i=0;i<typeRows.Length;i++){
            var row=typeRows[i];
            bool on=i<group.Count;
            Show(row,on);Show(bullets[i],false);
            if(!on)continue;
            var line=group[i];
            cursor+=line.gap;
            row.text=line.value;
            row.color=line.accent?Coal:Ink;
            float left=1046+(line.hang?38:0);
            float width=1046+Column-left;
            Rt(row).sizeDelta=new Vector2(width,70);
            row.fontSize=line.accent?41:38;
            Place(row,left+width*.5f,cursor);
            if(line.dot){Place(bullets[i],1065,cursor);Show(bullets[i],true);}
            cursor+=line.advance+extra;
        }
    }

    static readonly string[] numerals={"I","II","III","IV","V"};
    void OpenArticle(bool retain){
        revision=Shelf.Revision;
        var list=Shelf.Entries(page);
        chosen[page]=Clamp(Current,0,Max(0,list.Count-1));
        var item=list.Count>0?list[Current]:null;
        var art=item!=null?Artwork(item):null;
        bool person=page==People,exhibit=page==Evidence;
        bool profile=person&&art;
        bool named=profile&&item.title.Length>=1;
        string title=item?.title??Titles[page];
        Show(likeness,person||exhibit);
        Show(portrait,profile);
        Show(specimen,exhibit&&art);
        Show(blankLeaf,(exhibit||person)&&!art);
        Show(initial,named);
        Show(itemName,exhibit||person&&!named);
        Show(rubric,page==Rules);
        Show(frontispiece,page==Notes);
        float size=exhibit||item==null?.803f:1;
        Scale(likeness,size,size);

        if(profile){
            portrait.texture=art;portrait.uvRect=WindowOf(art);
        }else if(exhibit&&art){
            specimen.texture=art;
            float fit=616f/Max(art.width,art.height);
            Rt(specimen).sizeDelta=new Vector2(art.width*fit,art.height*fit);
        }
        if(named){
            authorInitial.text=title.Substring(0,1);
            authorInitial.color=ColorUtility.TryParseHtmlString("#"+item.colour,out var tone)?tone:Paper;
            bool split=title.Length==3;
            authorSecond.text=split?title.Substring(1,1):"";
            authorRest.text=title.Substring(split?2:1);
            int height=Min(98,412/Max(1,authorRest.text.Length));
            authorRest.fontSize=height;
            float extent=authorRest.text.Length*height;
            Place(authorRest,(split?332:247)+.5f*extent,740);
            Rt(authorRest).sizeDelta=new Vector2(extent+48,139);
        }else if(exhibit||person){
            itemFirst.text=title.Substring(0,1);
            itemRest.text=title.Substring(1);
            itemRest.fontSize=Min(57,635/Max(1,itemRest.text.Length));
        }else if(page==Rules){
            numeral.text=Current<numerals.Length?numerals[Current]:(Current+1).ToString();
            sectionTitle.text=title;
            sectionTitle.fontSize=Min(68,738/Max(1,title.Length));
        }else if(page==Notes){
            recordTitle.text=title;
            recordTitle.fontSize=Min(87,723/Max(1,title.Length));
        }
        LeafIndex=retain?LeafIndex:0;
        if(item==null){
            pagination=Compose(page==Evidence?"尚未收集到证物。":"");
        }else{
            ComposeBook(list);pagination=sections[Current];
        }
        LeafIndex=Clamp(LeafIndex,0,LeafCount-1);
        TypesetLeaf();
    }
}
