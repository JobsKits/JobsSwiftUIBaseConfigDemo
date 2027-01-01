const $ = id => document.getElementById(id)
// 列顺序和 preferences.js 的 languages 保持一致。包名、路径与命令不翻译。
const words = {
  labLimited: ["可查看目录与源码","Directory and source only","可查看目錄與原始碼","དཀར་ཆག་དང་ཁུངས་ཨང་ཁོ་ན།","一覧とソースのみ","Catalogue et code uniquement","Solo catálogo y código","Nur Verzeichnis und Quellcode","Только каталог и код","목록과 소스만 제공"],
  lab: ["交互体验","Playground","互動體驗","སྤེལ་རེས་ཉམས་མྱོང་།","体験ラボ","Démonstration","Práctica","Ausprobieren","Демонстрация","체험하기"],
  labIntro: ["原生应用支持 iPhone 和 iPad，iPad 可横竖屏使用。网页展示手机版，可在下方搜索 {n} 个入口。","The app runs on iPhone and iPad, with portrait and landscape layouts on iPad. Try the phone preview or search {n} entries below.","原生 App 支援 iPhone 和 iPad，iPad 可直向或橫向使用。網頁展示手機版，可在下方搜尋 {n} 個項目。","ཉེར་སྤྱོད་འདི་ iPhone དང་ iPad གཉིས་ཀར་སྤྱོད་ཐུབ། iPad ཐོག་འཕྲེད་དང་གཞུང་གཉིས་ཀར་ལྟ་ཐུབ། དྲ་ངོས་སུ་ཁ་པར་གྱི་རྣམ་པ་སྟོན། གཤམ་གྱི་དཀར་ཆག་ {n} ནས་འཚོལ།","アプリは iPhone と iPad に対応し、iPad では縦向きでも横向きでも使えます。スマホ版を試すか、下の一覧から {n} 件のデモを検索できます。","Disponible sur iPhone et iPad, avec les modes portrait et paysage sur iPad. Essayez la version téléphone ou parcourez les {n} entrées ci-dessous.","La app funciona en iPhone y iPad. En iPad puedes usarla en vertical u horizontal. Prueba la vista de teléfono o busca entre las {n} entradas del catálogo.","Die App läuft auf dem iPhone und auf dem iPad. Auf dem iPad unterstützt sie Hoch- und Querformat. Teste die Handyansicht oder durchsuche unten {n} Einträge.","Приложение работает на iPhone и iPad. На iPad доступны книжная и альбомная ориентации. Попробуйте версию для телефона или найдите пример в каталоге из {n} пунктов.","앱은 iPhone과 iPad를 지원하며 iPad에서는 가로와 세로 모두 사용할 수 있습니다. 휴대폰 화면을 체험하거나 아래에서 {n}개 항목을 검색하세요."],
  labHome: ["首页","Home","首頁","གཙོ་ངོས།","ホーム","Accueil","Inicio","Start","Главная","홈"],
  labRotate: ["拖动边框旋转，点此复位","Drag the frame to rotate. Tap to reset.","拖曳邊框旋轉，點此重設","མཐའ་འཐེན་ནས་སྐོར། མནན་ནས་བསྐྱར་སྒྲིག","枠をドラッグで回転、タップでリセット","Faites pivoter le cadre ou cliquez pour le réinitialiser","Arrastra el marco para girar o pulsa para restablecer","Zum Drehen Rahmen ziehen, zum Zurücksetzen klicken","Тяните за рамку для поворота. Нажмите для сброса.","테두리를 끌어 회전하고 눌러서 초기화하세요."],
  labGroup: ["全部分组","All groups","全部群組","ཚོགས་པ་ཚང་མ།","すべてのグループ","Tous les groupes","Todos los grupos","Alle Gruppen","Все группы","모든 그룹"],
  labSearch: ["搜索示例或路由","Search demos or routes","搜尋範例或路由","དཔེ་མཚོན་འཚོལ།","デモやルートを検索","Rechercher une démo","Buscar ejemplos o rutas","Beispiel oder Route suchen","Поиск примеров и путей","예제 또는 경로 검색"],
  labEmpty: ["没有匹配的示例","No matching demos","沒有符合的範例","མཐུན་པའི་དཔེ་མཚོན་མེད།","該当するデモがありません","Aucune démo trouvée","No hay resultados","Keine Treffer","Нет совпадений","일치하는 예제 없음"],
  labSource: ["查看源码","View source","查看原始碼","འབྱུང་ཁུངས་ལྟ།","ソースを見る","Voir le code","Ver código","Quellcode","Исходный код","소스 보기"],
  labMode: ["网页模拟","Web simulation","網頁模擬","དྲ་ངོས་ལད་ཟློས།","ウェブ上の再現","Simulation web","Simulación web","Websimulation","Веб-симуляция","웹 시뮬레이션"],
  labWeb: ["应用 Web 版","Web app","應用程式網頁版","དྲ་ངོས་མཉེན་ཆས།","ウェブ版","Application web","Aplicación web","Webanwendung","Веб-приложение","웹 앱"],
  labCaution: ["设备权限、原生服务和联网结果以实际运行环境为准。请使用示例数据。","Use sample data. Permissions, native services and network results depend on the actual device.","裝置權限、原生服務和連線結果以實際執行環境為準。請使用範例資料。","དཔེ་མཚོན་གྱི་གཞི་གྲངས་སྤྱོད། ཆོག་མཆན་དང་དྲ་རྒྱ་སྒྲིག་ཆས་ལ་རག་ལས།","サンプルデータをご利用ください。権限や通信、端末の機能は実機でご確認ください。","Utilisez des données fictives. Les autorisations, services natifs et connexions dépendent de l’appareil.","Usa datos de prueba. Los permisos, los servicios y la red dependen del dispositivo.","Bitte Beispieldaten verwenden. Berechtigungen, Systemdienste und Netzwerk auf dem Gerät prüfen.","Используйте тестовые данные. Разрешения, системные службы и сеть зависят от устройства.","예시 데이터를 사용하세요. 권한, 기기 기능, 네트워크 결과는 실제 기기에서 확인하세요."],
  labMore: ["同组示例","In this group","同組範例","ཚོགས་གཅིག་གི་དཔེ།","同じグループのデモ","Dans ce groupe","En este grupo","In dieser Gruppe","В этой группе","같은 그룹"],
  labGroups: ["功能分组","Groups","功能分組","སྡེ་ཚན།","グループ","Groupes","Grupos","Gruppen","Группы","그룹"],
  labDemos: ["示例入口","Demos","範例入口","དཔེ་མཚོན།","デモ","Exemples","Ejemplos","Beispiele","Примеры","예제"],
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
  missing: ["请加载当前工程的 .官网/Dependencies/graph.json","Open this project’s .官网/Dependencies/graph.json","請選取 graph.json","graph.json འདེམས།","graph.json を選択","Ouvrir graph.json","Abrir graph.json","graph.json öffnen","Откройте graph.json","graph.json 열기"],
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
  document.querySelectorAll('[data-t]:not(.phone-app *)').forEach(el=>el.textContent=t(el.dataset.t))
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
