import zipfile,re,json,sys
x=zipfile.ZipFile(sys.argv[1]).read('word/document.xml').decode()
paras=[]
for p in re.findall(r'<w:p[ >].*?</w:p>',x,re.S):
    t=''.join(re.findall(r'<w:t[^>]*>([^<]*)</w:t>',p))
    t=t.replace('&quot;','"').replace('&amp;','&').replace('&lt;','<').replace('&gt;','>').replace(' ',' ')
    t=re.sub(r'\s+',' ',t).strip()
    if t: paras.append(t)
groups=[];cur=None;mode=None
L=['А','Ә','Б']
for t in paras:
    if re.match(r'^\d\s*-\s*топқа$',t): cur={'questions':[],'answers':{}};groups.append(cur);mode='q';continue
    if 'сұрақтарының жауаптары' in t: mode='a';continue
    if mode=='a':
        m=re.match(r'^(\d)\s*-\s*([АӘБ])$',t); assert m,t; cur['answers'][int(m[1])]=m[2];continue
    # split inline options
    parts=re.split(r'\s*(?=(?<![А-Яа-яӘәҒғҚқҢңӨөҰұҮүҺһІі])[АӘБ]\))',t)
    for s in parts:
        s=s.strip()
        if not s: continue
        m=re.match(r'^([АӘБ])\)\s*(.*)$',s)
        if m: cur['questions'][-1]['options'].append(m[2].strip()); continue
        m=re.match(r'^(\d)\s*\.\s*(.*)$',s); assert m,s
        cur['questions'].append({'n':int(m[1]),'text':m[2].strip(),'options':[]})
out=[]
for gi,g in enumerate(groups):
    assert len(g['questions'])==5 and len(g['answers'])==5
    qs=[]
    for q in g['questions']:
        assert len(q['options'])==3,q
        qs.append({'text':q['text'],'options':q['options'],'correct':L.index(g['answers'][q['n']])})
    out.append(qs)
json.dump(out,sys.stdout,ensure_ascii=False,indent=2)
