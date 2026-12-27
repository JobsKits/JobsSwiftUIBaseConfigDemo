const $ = id => document.getElementById(id)
// 列顺序和 preferences.js 的 languages 保持一致。包名、路径与命令不翻译。
const words = {
  lede: ["查看 SwiftUI 组件的声明与实际锁定的 Pod，定位共享组件的使用方。","Compare SwiftUI Pod declarations with locked dependencies and their consumers.","查看 SwiftUI 元件宣告及鎖定的 Pod，找出共用元件的使用方。","SwiftUI གྲུབ་ཆའི་གསལ་བསྒྲགས་དང་གཏན་འཁེལ་ Pod བསྡུར་ནས་སྤྱོད་མཁན་འཚོལ།","SwiftUI の宣言と固定済み Pod を比較し、共有コンポーネントの利用元を調べます。","Comparez les déclarations SwiftUI et les Pods verrouillés pour identifier les utilisateurs des composants partagés.","Compara las declaraciones de SwiftUI y los Pods fijados para identificar quién usa los componentes compartidos.","SwiftUI-Deklarationen und fixierte Pods vergleichen und Nutzer gemeinsam verwendeter Komponenten finden.","Сравните объявления SwiftUI с закреплёнными Pods и найдите потребителей общих компонентов.","SwiftUI 선언과 고정된 Pod를 비교하고 공유 컴포넌트의 사용처를 확인하세요."],
  hook: ["pod install 或 pod update 成功退出后读取最终锁文件。跳过、只读和失败路径保留上一版。","After pod install or pod update succeeds. Skipped, read-only and failed runs preserve the last snapshot.","pod install 或 pod update 成功後讀取鎖定檔。略過、唯讀或失敗時保留前一版。","pod install ཡང་ན་ pod update ལེགས་གྲུབ་རྗེས་གཏན་འཁེལ་ཡིག་ཆ་ཀློག གཞན་དུ་པར་རྙིང་ཉར།","pod install または pod update 成功後にロックファイルを読み込みます。スキップ、読み取り専用、失敗時は前回の内容を保持します。","Lecture du fichier de verrouillage après réussite de pod install ou pod update. En cas d’omission, de lecture seule ou d’échec, la version précédente est conservée.","Se lee el archivo de bloqueo tras una ejecución correcta de pod install o pod update. Si se omite, falla o es de solo lectura, se conserva la versión anterior.","Nach erfolgreichem pod install oder pod update wird die Sperrdatei gelesen. Bei Überspringen, Schreibschutz oder Fehler bleibt der letzte Stand erhalten.","Файл фиксации читается после успешного pod install или pod update. При пропуске, режиме чтения или ошибке сохраняется предыдущая версия.","pod install 또는 pod update 성공 후 잠금 파일을 읽습니다. 건너뛰기, 읽기 전용, 실패 시 이전 버전을 유지합니다."],
  graph: ["依赖图谱","Dependencies","相依圖","རྟེན་འབྲེལ།","依存関係","Dépendances","Dependencias","Abhängigkeiten","Зависимости","의존성"],
  sources: ["数据来源","Sources","資料來源","ཁུངས།","データソース","Sources","Fuentes","Quellen","Источники","출처"],
  catalog: ["组件目录","Components","元件目錄","གྲུབ་ཆའི་དཀར་ཆག","コンポーネント一覧","Catalogue de composants","Catálogo de componentes","Komponentenkatalog","Каталог компонентов","컴포넌트 목록"],
  system: ["跟随系统","System","跟隨系統","མ་ལག་ལ་བསྟུན།","システム","Système","Sistema","System","Система","시스템 설정"],
  day: ["白天","Light","白天","འོད་གསལ།","ライト","Clair","Claro","Hell","Светлая","라이트"],
  night: ["黑夜","Dark","黑夜","མུན་ནག","ダーク","Sombre","Oscuro","Dunkel","Тёмная","다크"],
  theme: ["主题","Theme","主題","བརྗོད་གཞི།","テーマ","Thème","Tema","Design","Тема","테마"],
  language: ["语言","Language","語言","སྐད་ཡིག","言語","Langue","Idioma","Sprache","Язык","언어"],
  declared: ["声明","Declared","宣告","གསལ་བསྒྲགས།","宣言","Déclarées","Declaradas","Deklariert","Заявлено","선언"],
  resolved: ["锁定","Resolved","鎖定","གཏན་འཁེལ།","固定","Résolues","Resueltas","Aufgelöst","Закреплено","고정"],
  copy: ["复制节点","Copy node","複製節點","ཚིགས་བཤུ།","ノードをコピー","Copier le nœud","Copiar nodo","Knoten kopieren","Копировать узел","노드 복사"],
  copied: ["已复制","Copied","已複製","འདྲ་བཤུས་ཟིན།","コピーしました","Copié","Copiado","Kopiert","Скопировано","복사됨"],
  search: ["搜索包名或版本","Search package or version","搜尋套件名稱或版本","ཐུམ་བུའམ་པར་གཞི་འཚོལ།","名前またはバージョンを検索","Chercher un paquet ou une version","Buscar paquete o versión","Paket oder Version suchen","Найти пакет или версию","패키지 또는 버전 검색"],
  all: ["全部节点","All nodes","全部節點","ཚིགས་ཚང་མ།","全ノード","Tous","Todos","Alle","Все","전체"],
  local: ["内部节点","Internal","內部節點","ནང་ཁུལ།","内部","Internes","Internos","Intern","Внутренние","내부"],
  other: ["其他节点","Other nodes","其他節點","གཞན།","その他","Autres","Otros","Andere","Прочие","기타"],
  direct: ["直接引入","Direct","直接引入","ཐད་ཀར།","直接","Directes","Directas","Direkt","Прямые","직접"],
  indirect: ["传递依赖","Transitive","間接相依","བརྒྱུད་ནས།","間接","Indirectes","Transitivas","Indirekt","Косвенные","간접"],
  scope: ["筛选节点","Filter nodes","篩選節點","ཚིགས་འདེམས།","ノードを絞り込む","Filtrer les nœuds","Filtrar nodos","Knoten filtern","Фильтр узлов","노드 필터"],
  nodes: ["个节点","nodes","個節點","ཚིགས།","ノード","nœuds","nodos","Knoten","узлов","개 노드"],
  edges: ["条关系","edges","條關係","འབྲེལ་བ།","エッジ","liens","enlaces","Kanten","связей","개 연결"],
  none: ["没有匹配的节点","No results","無相符節點","མ་རྙེད།","該当なし","Aucun résultat","Sin resultados","Keine Treffer","Нет результатов","결과 없음"],
  uses: ["依赖项","Requires","相依套件","རྟེན་བྱ།","依存先","Dépend de","Requiere","Benötigt","Зависит от","의존 대상"],
  used: ["使用方","Used by","使用方","སྤྱོད་མཁན།","利用元","Utilisé par","Usado por","Genutzt von","Используется","사용처"],
  deep: ["含间接关系","Include indirect","含間接關係","བརྒྱུད་འབྲེལ་ཚུད།","間接も含む","Inclure les liens indirects","Incluir indirectas","Indirekte einschließen","Включая косвенные","간접 포함"],
  hint: ["拖动旋转 · 点击节点切换","Drag to rotate · Select a node","拖曳旋轉 · 點選節點切換","འདྲུད་ནས་སྐོར། ཚིགས་འདེམས།","ドラッグで回転・タップで選択","Glisser pour tourner · Choisir un nœud","Arrastra para girar · Elige un nodo","Ziehen zum Drehen · Knoten auswählen","Тяните для поворота · Выберите узел","끌어서 회전 · 노드 선택"],
  empty: ["没有记录到这类关系","No links of this type recorded","未記錄此類關係","འབྲེལ་བ་མེད།","該当する関係なし","Aucun lien de ce type","No hay relaciones de este tipo","Keine solchen Verbindungen","Связей этого типа нет","해당 연결 없음"],
  missing: ["请加载当前工程的 官网/Dependencies/graph.json","Open this project’s 官网/Dependencies/graph.json","請選取 graph.json","graph.json འདེམས།","graph.json を選択","Ouvrir graph.json","Abrir graph.json","graph.json öffnen","Откройте graph.json","graph.json 열기"],
  basis: ["清单与范围","Scope","清單與範圍","རྒྱ་ཁྱོན།","対象範囲","Périmètre","Alcance","Umfang","Область","범위"],
  verify: ["只读核对","Verify","唯讀檢查","ཞིབ་བཤེར།","読み取り専用の検証","Vérification","Verificación","Prüfung","Проверка","검증"],
  trigger: ["更新时机","Updates","更新時機","གསར་བརྗེ།","更新時期","Mises à jour","Actualización","Aktualisierung","Обновление","업데이트"],
  docs: ["工程资料","Project","專案資料","ལས་གཞི།","プロジェクト","Projet","Proyecto","Projekt","Проект","프로젝트"],
  noLock: ["没有完整锁图，仅展示清单声明。","No complete lock graph available. Showing declarations only.","鎖定圖不完整，僅顯示宣告。","གཏན་འཁེལ་མ་ཚང་། གསལ་བསྒྲགས་ཁོ་ན།","固定情報が不完全なため宣言のみ表示。","Verrouillage incomplet. Déclarations uniquement.","Bloqueo incompleto. Solo declaraciones.","Unvollständige Lockdatei. Nur Deklarationen.","Нет полного графа. Только объявления.","잠금 정보가 불완전하여 선언만 표시합니다."],
  first: ["回到顶部","Top","回到頁首","ཤོག་ངོས་ཀྱི་མགོར་ལོག","ページの先頭へ","Haut de page","Volver al inicio","Zum Seitenanfang","К началу страницы","맨 위로"],
  last: ["到达底部","Bottom","前往頁尾","ཤོག་ངོས་ཀྱི་མཐར་སྐྱོད།","ページの末尾へ","Bas de page","Ir al final","Zum Seitenende","В конец страницы","맨 아래로"],
  out: ["缩小","Zoom out","縮小","ཆུང་གཏོང་།","縮小","Réduire","Reducir","Verkleinern","Уменьшить","축소"],
  in: ["放大","Zoom in","放大","ཆེར་གཏོང་།","拡大","Agrandir","Ampliar","Vergrößern","Увеличить","확대"],
  reset: ["复位","Reset","重設","སླར་གསོ།","リセット","Réinitialiser","Restablecer","Zurücksetzen","Сбросить","초기화"],
  map: ["直连关系预览，左右方向键旋转，加减号缩放，Home 复位","Direct neighbors. Arrow keys rotate, + and − zoom, Home resets.","直連預覽。方向鍵旋轉，加減鍵縮放，Home 重設。","མདའ་རྟགས་ཀྱིས་སྐོར། + − ཆེ་ཆུང་། Home སླར་གསོ།","矢印で回転、＋と−で拡大縮小、Home でリセット","Flèches pour tourner, + et − pour zoomer, Home pour réinitialiser","Flechas para girar, + y − para acercar o alejar, Home para restablecer","Pfeile zum Drehen, + und − zum Zoomen, Home zum Zurücksetzen","Стрелки — поворот, + и − — масштаб, Home — сброс","화살표로 회전, +와 −로 확대 및 축소, Home으로 초기화"],
  details: ["最多展示六个直连节点，完整关系列于图下。","Up to six direct neighbors. See the full list below.","最多顯示六個直連節點，完整清單在下方。","ཐད་ཀར་འབྲེལ་བ་དྲུག་བར་སྟོན། ཐོ་ཚང་མ་གཤམ་དུ་ཡོད།","直接の関係を最大 6 件表示。全件は下の一覧へ。","Jusqu’à six voisins directs. Liste complète ci-dessous.","Hasta seis nodos directos. Lista completa debajo.","Bis zu sechs direkte Nachbarn. Vollständige Liste unten.","До шести соседей. Полный список ниже.","직접 연결된 노드 최대 6개. 전체 목록은 아래에 있습니다."],
  notes: ["含脚本目录的 CodeGraph 挂载 Pod。共享 Pod 以宿主锁文件为准，未重复扫描其他仓。","Includes the CodeGraph integration Pod under Scripts. Shared Pods follow the host lockfile without rescanning other repositories.","含指令碼目錄的 CodeGraph 掛載 Pod。共用 Pod 依主程式鎖定檔，不重複掃描其他儲存庫。","ཡིག་ཆའི་དཀར་ཆག་གི་ CodeGraph Pod ཚུད། མཉམ་སྤྱོད་ Pod གཙོ་བོའི་གཏན་འཁེལ་ཡིག་ཆ་ནས་ལེན། མཛོད་གཞན་བསྐྱར་བཤེར་མི་བྱ།","スクリプトディレクトリの CodeGraph 連携 Pod を含みます。共有 Pod はホストのロックファイルに従い、他のリポジトリは再走査しません。","Inclut le Pod CodeGraph du dossier des scripts. Les Pods partagés suivent le fichier de verrouillage de l’hôte, sans réanalyse des autres dépôts.","Incluye el Pod de integración CodeGraph de la carpeta de scripts. Los Pods compartidos siguen el archivo de bloqueo de la aplicación sin volver a analizar otros repositorios.","Enthält das CodeGraph-Pod im Skriptverzeichnis. Geteilte Pods folgen der Sperrdatei des Hosts. Andere Repositorys werden nicht erneut eingelesen.","Учтён Pod CodeGraph из папки скриптов. Общие Pods берутся из файла фиксации приложения, другие репозитории повторно не сканируются.","스크립트 폴더의 CodeGraph 연동 Pod를 포함합니다. 공유 Pod는 호스트 잠금 파일을 따르며 다른 저장소를 다시 검사하지 않습니다."]
}
const t = key => words[key][prefs.languages.indexOf(document.documentElement.lang)]
function scopeNotes() {
  const source = data.notes || []
  if (!source.length || document.documentElement.lang === 'zh-CN') return source
  const lines = [t('notes')]
  return lines
}
let data, graph, internal, current, mode='declared', side='down', links, matches, selected, copyTimer
const scene = createScene($('map'),name=>choose(name,true))
function badge(node) {
  return graph.versions?.[node] || ''
}
function fit() {
  const el = document.querySelector('h1')
  el.style.fontSize=''
  for(let step=0;step<4 && el.scrollWidth>el.clientWidth;step++) {
    el.style.fontSize=(parseFloat(getComputedStyle(el).fontSize)*el.clientWidth/el.scrollWidth-.65)+'px'
  }
}
function limits() {
  const max = document.documentElement.scrollHeight - innerHeight
  $('jump').hidden=max<=1
  $('first').disabled=scrollY<=1
  $('last').disabled=scrollY>=max-1
}
function translate() {
  document.querySelectorAll('[data-t]').forEach(el=>el.textContent=t(el.dataset.t))
  for (const key of ['language','theme','map','scope','search','first','last','in','out','reset']) {
    $(key).setAttribute('aria-label', t(key))
    $(key).title=t(key)
  }
  $('search').placeholder=t('search')
  document.querySelector('.legend').title=t('details')
  const locale = document.querySelector('.locale')
  locale.textContent = $('language').querySelector('[lang="' + document.documentElement.lang + '"]').textContent.split(' ').slice(1).join(' ')
  if (graph) {
    // 仅更新说明，避免重建图谱、重置筛选或滚动位置。
    renderStats()
    renderMeta()
    renderLinkLabels()
    if (!matches.length) $('results').textContent=t('none')
    if (!$('related').children.length) $('related').textContent=t('empty')
  }
  fit()
  limits()
}
function setMode(next) {
  mode=next
  graph = next==='resolved' ? data.resolved : data
  internal = new Set(graph.internal || data.internal)
  links = new Map(graph.nodes.map(name=>[name,{up:[],down:[]}]))
  for (const [from,to] of graph.edges) {
    links.get(from).down.push(to)
    links.get(to).up.push(from)
  }
  if (!links.has(current)) {
    const score = name => {
      const {up,down} = links.get(name)
      return (internal.has(name)?5:0) + (up.length && down.length ? 8 : 0) + Math.min(6,up.length+down.length)
    }
    current = graph.nodes.reduce((a,b)=>score(a)>=score(b)?a:b)
  }
  $('scope').value='all'
  $('search').value=''
  $('scope').querySelector('[value=direct]').hidden = !graph.direct
  $('scope').querySelector('[value=indirect]').hidden = !graph.direct || next!=='resolved'
  side = links.get(current).down.length ? 'down':'up'
  refresh()
}
function renderStats() {
  $('resolved').hidden = !data.resolved
  for (const key of ['declared','resolved']) $(key).setAttribute('aria-pressed',String(mode===key))
  $('stats').textContent = `${graph.nodes.length} ${t('nodes')}  ·  ${graph.edges.length} ${t('edges')}`
  $('notes').textContent = [...scopeNotes(),...(!data.resolved?[t('noLock')]:[])].join(' ')
}
function refresh() {
  renderStats()
  filter()
  describe()
}
function button(name) {
  const b = document.createElement('button')
  b.textContent=name
  b.title = [name,badge(name)].filter(Boolean).join(' · ')
  b.onclick=()=>choose(name,true)
  return b
}
function filter() {
  if(!graph) return
  const q = $('search').value.trim().toLowerCase()
  const scope = $('scope').value
  const direct = new Set(graph.direct)
  matches = graph.nodes.filter(name=>{
    if (scope==='local'&&!internal.has(name) || scope==='other'&&internal.has(name)) return false
    if (scope==='direct'&&!direct.has(name)) return false
    if (scope==='indirect'&&(direct.has(name)||!links.get(name).up.length)) return false
    return !q || (name+' '+badge(name)).toLowerCase().includes(q)
  })
  $('total').textContent=matches.length
  selected = null
  const list=$('results')
  list.replaceChildren(...matches.map(name=>{
    const b=button(name)
    b.textContent=''
    const span=document.createElement('span')
    span.textContent=name
    b.append(span)
    if(internal.has(name)) b.className='local'
    if(name===current) { b.setAttribute('aria-current','true');selected=b }
    const small=document.createElement('small')
    small.textContent=links.get(name).down.length+' ↗'
    b.append(small)
    b.onclick=()=>choose(name,false,b)
    return b
  }))
  list.scrollTop=0
  if (selected && !q) {
    list.scrollTop=selected.getBoundingClientRect().top-list.getBoundingClientRect().top-list.clientHeight/2+selected.offsetHeight/2
  }
  if (!matches.length) list.textContent=t('none')
}
function choose(name,fromChart,b) {
  current=name
  if (!links.get(name)[side].length) side=side==='up'?'down':'up'
  if(fromChart) {
    if (!matches.includes(name)) {
      $('search').value=''
      $('scope').value='all'
      filter()
    }
    b=$('results').children[matches.indexOf(name)]
    if(b) {
      const box=$('results').getBoundingClientRect()
      $('results').scrollTop+=b.getBoundingClientRect().top-box.top-box.height/2+b.offsetHeight/2
    }
  }
  selected?.removeAttribute('aria-current')
  selected=b
  selected?.setAttribute('aria-current','true')
  describe()
}
function related(dir) {
  const seen=new Set([current])
  for (const name of seen) {
    for (const item of links.get(name)[dir]) seen.add(item)
    if (!$('deep').checked) break
  }
  seen.delete(current)
  return [...seen]
}
function renderLinkLabels() {
  let visible
  for(const key of ['down','up']) {
    const list=related(key)
    $(key).textContent=t(key==='down'?'uses':'used')+'  '+list.length
    $(key).setAttribute('aria-pressed',String(side===key))
    if (side === key) visible = list
  }
  return visible
}
function showLinks() {
  const list = renderLinkLabels()
  $('related').replaceChildren(...list.map(button))
  if(!list.length) $('related').textContent=t('empty')
  $('related').scrollTop=0
}
function renderMeta() {
  const type=internal.has(current)?'local':'other'
  const spec=data.specs?.find(row=>row.name===current)
  $('meta').textContent=[t(type),badge(current)].filter(Boolean).join(' · ')
  if (spec?.path) {
    const a = document.createElement('a')
    a.href = 'https://github.com/JobsKits/JobsSwiftUIBaseConfigDemo/blob/main/'+spec.path.split('/').map(encodeURIComponent).join('/')
    a.textContent = spec.path+' ↗'
    a.target='_blank'
    a.rel='noopener noreferrer'
    $('meta').append(' · ',a)
  }
}
function describe() {
  clearTimeout(copyTimer)
  $('copy').textContent=t('copy')
  $('name').textContent=current
  renderMeta()
  const {down,up}=links.get(current)
  const list=[{name:current}]
  for(let i=0;i<6;i++) for(const [kind,name] of [['up',up[i]],['down',down[i]]]) {
    if(name && list.length<7 && !list.some(item=>item.name===name)) list.push({kind,name})
  }
  scene(list)
  showLinks()
}
function start(value) {
  if(value?.schemaVersion!==1 || !value.nodes?.length || !Array.isArray(value.internal)) throw Error('Unsupported graph')
  for(const group of [value,value.resolved].filter(Boolean)) {
    const nodes=new Set(group.nodes)
    if (!nodes.size || nodes.size!==group.nodes.length || !group.nodes.every(n=>typeof n==='string') ||
        !group.edges.every(([a,b])=>nodes.has(a)&&nodes.has(b))) throw Error('Invalid edges')
  }
  data=value
  $('notice').hidden=true
  setMode('declared')
  limits()
}
$('copy').onclick=async()=>{
  if(!graph) return
  const raw=JSON.stringify({name:current,mode,version:badge(current),...links.get(current)},null,2)
  try { await navigator.clipboard.writeText(raw) }
  catch { window.prompt(t('copy'),raw);return }
  $('copy').textContent=t('copied')
  clearTimeout(copyTimer)
  copyTimer=setTimeout(()=>$('copy').textContent=t('copy'),1600)
}
for(const key of ['language','theme']) {
  $(key).value=prefs.state[key]
  $(key).onchange=()=>prefs.set(key,$(key).value)
}
for(const key of ['declared','resolved']) $(key).onclick=()=>{if(data && (key==='declared'||data.resolved)) setMode(key)}
for(const key of ['down','up']) $(key).onclick=()=>{if(graph) {side=key;showLinks()}}
$('deep').onchange=()=>{if(graph)showLinks()}
$('scope').onchange=filter
$('search').oninput=filter
$('search').onkeydown=e=>{if(e.key==='Enter') $('results').querySelector('button')?.click()}
$('first').onclick=()=>scrollTo(0,0)
$('last').onclick=()=>scrollTo(0,document.documentElement.scrollHeight)
window.addEventListener('site-language',translate)
window.addEventListener('scroll',limits,{passive:true})
new ResizeObserver(()=>{fit();limits()}).observe(document.body)
$('load').onchange=async e=>{
  try { start(JSON.parse(await e.target.files[0].text())) }
  catch { $('notice').hidden=false }
}
translate()
async function load() {
  if(location.protocol!=='file:') {
    const response=await fetch('./Dependencies/graph.json',{cache:'no-cache'})
    if(!response.ok) throw Error('Missing graph')
    return start(await response.json())
  }
  await new Promise((resolve,reject)=>{
    const script=document.createElement('script')
    script.src='./Dependencies/offline.js'
    script.onload=resolve
    script.onerror=reject
    document.head.append(script)
  })
  start(window.JobsGraph)
}
load().catch(()=>{$('notice').hidden=false})
