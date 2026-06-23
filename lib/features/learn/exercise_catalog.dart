import 'learn_article.dart';

/// Esercizi di mindfulness e regolazione emotiva, in versione breve e amichevole
/// per la Libreria. Adattati dal documento di ricerca `docs/Mindfullness.md`
/// (40 esercizi, 8 categorie cliniche) e ricondotti alle 4 categorie della
/// Libreria. Contenuto EDUCATIVO, non clinico né sostitutivo di un consulto.
///
/// NB: gli esercizi 1 ("4-4-6"), 8 ("5-4-3-2-1"), 13 ("primo piccolo passo") e
/// 14 ("rituale serale") del documento sono già presenti in `learnCatalog` come
/// articoli iniziali: qui ci sono i restanti 36.
const List<LearnArticle> mindfulnessExercises = [
  // — Respiro e regolazione del sistema nervoso —
  LearnArticle(
    id: 'mind-respiro-osservato',
    title: 'Respiro osservato',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Appoggia una mano sulla pancia e per qualche minuto limitati a sentire "
        "il respiro che entra ed esce, senza cambiarlo. Non c'è niente da fare: "
        "solo notare il movimento. Riporta la mente al respiro ogni volta che si distrae.",
  ),
  LearnArticle(
    id: 'anx-ossigeno',
    title: 'Un respiro che scioglie la tensione',
    category: LearnCategory.anxiety,
    minutes: 3,
    body: "Fai qualche respiro profondo e lento. Nell'ultima inspirazione immagina "
        "l'aria che riempie tutto il corpo, dalla testa ai piedi. Espirando, lascia "
        "andare insieme all'aria anche la tensione dei muscoli.",
  ),
  LearnArticle(
    id: 'mind-onde',
    title: 'Il respiro come onde',
    category: LearnCategory.mindfulness,
    minutes: 1,
    body: "Per mezzo minuto osserva il tuo respiro come fossero onde del mare: "
        "alcune calme e regolari, altre più mosse. Non cercare di cambiarle, "
        "nota soltanto com'è l'onda di adesso.",
  ),
  LearnArticle(
    id: 'anx-conta-respiro',
    title: 'Conta il respiro per fermare i pensieri',
    category: LearnCategory.anxiety,
    minutes: 3,
    body: "Quando i pensieri si rincorrono, respira con la pancia contando "
        "lentamente a ogni inspirazione ed espirazione. Dare alla mente un ritmo "
        "da seguire le toglie spazio per rimuginare.",
  ),
  LearnArticle(
    id: 'mind-bodyscan-peso',
    title: 'Body scan con un piccolo peso',
    category: LearnCategory.mindfulness,
    minutes: 5,
    body: "Sdraiati e appoggia un oggetto leggero (un sassolino, un libretto) sulla "
        "pancia. Segui con l'attenzione come sale e scende a ogni respiro. Se la "
        "mente vaga, il piccolo peso ti riporta dolcemente al corpo.",
  ),
  LearnArticle(
    id: 'anx-autogeno',
    title: 'Calore e pesantezza',
    category: LearnCategory.anxiety,
    minutes: 5,
    body: "Sdraiato in un posto tranquillo, ripeti mentalmente frasi semplici come "
        "«le braccia sono calde e pesanti», parte per parte del corpo. Suggerendo "
        "calore e peso, il corpo si distende e l'ansia trova meno spazio.",
  ),
  // — Ancoraggio sensoriale e grounding —
  LearnArticle(
    id: 'mind-tre-suoni',
    title: 'Nota tre suoni',
    category: LearnCategory.mindfulness,
    minutes: 1,
    body: "Fermati un istante e individua tre suoni intorno a te che di solito non "
        "noti: un ronzio, il traffico lontano, una sedia che scricchiola. Sposti "
        "così l'attenzione dai pensieri al mondo reale.",
  ),
  LearnArticle(
    id: 'anx-piedi-terra',
    title: 'Senti i piedi a terra',
    category: LearnCategory.anxiety,
    minutes: 1,
    body: "In una situazione tesa, muovi un po' le dita dei piedi e premi le piante "
        "contro il pavimento, notandone la solidità. Quel senso di stabilità fisica "
        "si trasmette alla mente.",
  ),
  LearnArticle(
    id: 'mind-camminata',
    title: 'Camminata consapevole',
    category: LearnCategory.mindfulness,
    minutes: 5,
    body: "Cammina più lentamente del solito e porta l'attenzione al contatto del "
        "piede con il suolo: il tallone, la pianta, la spinta delle dita. Allenare "
        "l'attenzione su un gesto semplice la rende più stabile.",
  ),
  LearnArticle(
    id: 'mind-natura',
    title: 'Bagno di natura',
    category: LearnCategory.mindfulness,
    minutes: 10,
    body: "Quando puoi, immergiti in un ambiente naturale: un bosco, un parco, una "
        "spiaggia. Cammina senza fretta e lascia che vista, suoni e profumi "
        "alleggeriscano la mente dal rumore della città.",
  ),
  // — Quotidianità: disattivare il pilota automatico —
  LearnArticle(
    id: 'mind-stretching',
    title: 'Stretching consapevole',
    category: LearnCategory.mindfulness,
    minutes: 10,
    body: "Anche dieci minuti di stretching o yoga dolce aiutano a rientrare nel "
        "corpo dopo ore da seduto. Porta l'attenzione alle zone più tese e al "
        "respiro: diventa una piccola meditazione in movimento.",
  ),
  LearnArticle(
    id: 'mind-mangiare',
    title: 'Mangiare con consapevolezza',
    category: LearnCategory.mindfulness,
    minutes: 5,
    body: "A un pasto o uno spuntino, osserva il cibo prima di mangiarlo: colori, "
        "profumo, consistenza. Poi assapora lentamente, un boccone alla volta. "
        "Aiuta a sentirti sazio e a goderti di più ciò che mangi.",
  ),
  LearnArticle(
    id: 'mind-denti',
    title: 'Lavarsi i denti con presenza',
    category: LearnCategory.mindfulness,
    minutes: 2,
    body: "Invece di pianificare la giornata, usa quei due minuti per notare le "
        "sensazioni: l'acqua, il suono dello spazzolino, il sapore del dentifricio, "
        "il movimento in bocca. Un modo semplice per ancorarti al presente.",
  ),
  LearnArticle(
    id: 'mind-risveglio',
    title: 'Risveglio dei sensi',
    category: LearnCategory.mindfulness,
    minutes: 2,
    body: "Appena sveglio, prima di alzarti, ascolta i suoni, senti la temperatura "
        "dell'aria sulla pelle, osserva la luce nella stanza. Un piccolo cuscinetto "
        "di calma prima che la fretta prenda il via.",
  ),
  // — Stati emotivi acuti: micro-consapevolezza —
  LearnArticle(
    id: 'anx-sopraffazione',
    title: 'Dove sento la sopraffazione?',
    category: LearnCategory.anxiety,
    minutes: 3,
    body: "Quando ti senti sopraffatto, chiediti: «cosa provo esattamente nel corpo, "
        "ora?». Trova i muscoli contratti (spalle, mascella) e rilassali a poco a "
        "poco, mentre ascolti i suoni intorno a te.",
  ),
  LearnArticle(
    id: 'mind-dolore-gentile',
    title: 'Gentilezza verso il dolore',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Davanti a un dolore fisico, prova a separare la sensazione pura dalla "
        "rabbia o frustrazione che la accompagna. Poi appoggia una mano sulla zona "
        "dolente con gentilezza: riduce la sofferenza che aggiungiamo al dolore.",
  ),
  LearnArticle(
    id: 'anx-fretta',
    title: 'Rallenta la fretta',
    category: LearnCategory.anxiety,
    minutes: 1,
    body: "Quando senti l'urgenza che ti spinge, fermati un attimo e controlla due "
        "cose: quanto è teso il corpo e com'è il respiro. Riporta il respiro a un "
        "ritmo calmo: spesso l'allarme era solo apparente.",
  ),
  LearnArticle(
    id: 'anx-fuori-non-dentro',
    title: 'Guarda fuori, non dentro',
    category: LearnCategory.anxiety,
    minutes: 2,
    body: "Se ti senti inadeguato o «fuori posto», sposta l'attenzione all'esterno "
        "con domande neutre: «cosa vedo nella stanza? quali suoni sento?». Osservare "
        "senza giudicare smorza il giudizio su di sé.",
  ),
  LearnArticle(
    id: 'mind-vuoto',
    title: 'Stare nel vuoto senza riempirlo',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Quando arriva un senso di vuoto, invece di riempirlo subito (cibo, "
        "scrolling…), prova a restarci con i sensi: nota i suoni, i dettagli "
        "intorno, fai qualche movimento lento. Un contatto semplice con te stesso.",
  ),
  LearnArticle(
    id: 'sleep-stanchezza',
    title: 'Ascolta la stanchezza',
    category: LearnCategory.sleep,
    minutes: 2,
    body: "Quando sei stanco, invece di forzarti con la caffeina, indaga con "
        "curiosità: quali muscoli portano il peso? Quali piccoli stiramenti "
        "alleggeriscono la schiena? A volte il corpo chiede solo una pausa.",
  ),
  // — Abilità DBT —
  LearnArticle(
    id: 'mind-dbt-osservare',
    title: 'DBT · Osservare',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Allenati a notare ciò che provi — un'emozione, un pensiero, una "
        "sensazione — senza reagire. Lascia che le esperienze passino come nuvole "
        "nel cielo: non aggrapparti, non respingerle.",
  ),
  LearnArticle(
    id: 'mind-dbt-descrivere',
    title: 'DBT · Descrivere',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Dopo aver osservato, metti in parole neutre ciò che senti: invece di "
        "«sto malissimo, sono un fallito», prova «sento una stretta al petto e c'è "
        "il pensiero che fallirò». Dare un nome ai vissuti li rende meno travolgenti.",
  ),
  LearnArticle(
    id: 'mind-dbt-partecipare',
    title: 'DBT · Partecipare',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Immergiti completamente in ciò che stai facendo, diventando tutt'uno con "
        "l'azione — che sia camminare, parlare o lavorare con le mani. È lo stato di "
        "«flusso»: meno autocritica, più presenza.",
  ),
  LearnArticle(
    id: 'mind-dbt-non-giudicare',
    title: 'DBT · Senza giudicare',
    category: LearnCategory.mindfulness,
    minutes: 5,
    body: "Durante la giornata, nota quando la mente etichetta le cose come «giuste» "
        "o «sbagliate». Non devi smettere di giudicare: basta accorgertene e lasciar "
        "scivolare il giudizio, tornando ai fatti.",
  ),
  LearnArticle(
    id: 'prod-una-cosa',
    title: 'DBT · Una cosa per volta',
    category: LearnCategory.productivity,
    minutes: 5,
    body: "Fai una cosa sola alla volta: se cammini, cammina; se mangi, mangia. "
        "Quando una notifica o un pensiero ti distrae, notalo, lascialo andare e "
        "torna con calma all'unica azione scelta.",
  ),
  LearnArticle(
    id: 'prod-cio-che-funziona',
    title: 'DBT · Fare ciò che funziona',
    category: LearnCategory.productivity,
    minutes: 3,
    body: "Invece di insistere su ciò che è «giusto» o di farti guidare "
        "dall'orgoglio, chiediti: qual è la cosa più utile per il mio obiettivo, qui "
        "e ora? Scegli l'efficacia, non l'aver ragione.",
  ),
  LearnArticle(
    id: 'mind-mente-saggia',
    title: 'La mente saggia',
    category: LearnCategory.mindfulness,
    minutes: 5,
    body: "Tra la mente emotiva (solo istinto) e quella razionale (solo logica) c'è "
        "una terza via: la mente saggia, che unisce le due. Prima di una decisione "
        "importante, fermati e chiediti cosa ti dice quella parte equilibrata.",
  ),
  LearnArticle(
    id: 'mind-miti-flessibile',
    title: 'Mettere in dubbio i propri «miti»',
    category: LearnCategory.mindfulness,
    minutes: 10,
    body: "Scegli una convinzione rigida su di te o sul mondo e leggila ad alta voce "
        "a una persona di fiducia, che ti farà qualche domanda. Sentire i propri "
        "«miti» dall'esterno apre uno spiraglio di flessibilità.",
  ),
  // — Età evolutiva e neurodivergenze —
  LearnArticle(
    id: 'mind-matita',
    title: 'La matita che respira (per bambini)',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Tieni una matita orizzontale all'altezza del petto. Inspirando dal naso "
        "alzala lentamente; espirando dalla bocca abbassala. Ripeti 5 volte: rende "
        "visibile il respiro e aiuta a concentrarsi.",
  ),
  LearnArticle(
    id: 'mind-nuvole',
    title: 'Il respiro delle nuvole (per bambini)',
    category: LearnCategory.mindfulness,
    minutes: 3,
    body: "Immagina che pensieri e preoccupazioni siano nuvole nel cielo della "
        "mente. Non lottare con loro: guardale passare, spinte dal vento del tuo "
        "respiro. È un modo gentile per «lasciar andare».",
  ),
  LearnArticle(
    id: 'mind-fiore-gruppo',
    title: 'Un fiore per conoscersi (in gruppo)',
    category: LearnCategory.mindfulness,
    minutes: 15,
    body: "In gruppo o in classe, condividete su un cartellone le proprie esperienze "
        "ed emozioni. Scoprire quante somiglianze ci sono, anche nelle difficoltà, "
        "riduce il senso di solitudine e crea empatia.",
  ),
  LearnArticle(
    id: 'prod-focus-adhd',
    title: 'Momento focus (utile con l\'ADHD)',
    category: LearnCategory.productivity,
    minutes: 5,
    body: "Alterna brevi momenti di movimento, per scaricare energia, a piccoli "
        "compiti svolti con attenzione piena. Cicli corti e intensi, con un "
        "traguardo chiaro, aiutano a ritrovare il focus.",
  ),
  // — Supporti tangibili, routine e gamification —
  LearnArticle(
    id: 'mind-barattolo',
    title: 'Il barattolo della consapevolezza',
    category: LearnCategory.mindfulness,
    minutes: 2,
    body: "Riempi un barattolo con tanti bigliettini: frasi gentili, domande su di "
        "te, micro-esercizi. Ogni giorno pescane uno: il piccolo rito ti ricorda di "
        "fermarti e prenderti cura di te.",
  ),
  LearnArticle(
    id: 'mind-libro',
    title: 'Un libro come medicina',
    category: LearnCategory.mindfulness,
    minutes: 15,
    body: "Cerca un libro che parli proprio dello stato d'animo che stai vivendo e "
        "immergiti nella lettura. Ritrovarsi nelle storie degli altri è un rifugio e "
        "aiuta a elaborare ciò che provi, rallentando i ritmi.",
  ),
  LearnArticle(
    id: 'prod-30giorni',
    title: 'La sfida dei 30 giorni',
    category: LearnCategory.productivity,
    minutes: 5,
    body: "Scegli una piccola pratica (10 minuti di meditazione, un momento di "
        "grounding…) e segna ogni giorno se l'hai fatta, per 30 giorni. Vedere i "
        "progressi sul foglio dà motivazione e trasforma il gesto in abitudine.",
  ),
  LearnArticle(
    id: 'prod-diario-abilita',
    title: 'Diario delle abilità',
    category: LearnCategory.productivity,
    minutes: 10,
    body: "A fine settimana, ripensa ai momenti difficili e annota quali abilità hai "
        "usato (osservare, descrivere, una cosa per volta…), cosa è successo e dove. "
        "Rileggere aiuta a capire cosa funziona davvero per te.",
  ),
];
