/// The caller's line for each number, 1 to 90: first as shown on screen, then in
/// Telugu script, which Telugu voices need to pronounce it properly.
const calls = <(String, String)>[
  // 1 to 10
  ('Okate okati, anna okkade!', 'ఒకటే ఒకటి, అన్న ఒక్కడే!'),
  ('Iddaru iddare, dongalu iddare!', 'ఇద్దరూ ఇద్దరే, దొంగలు ఇద్దరే!'),
  (
    'Mugguru kalisthe mucchatle mucchatlu!',
    'ముగ్గురు కలిస్తే ముచ్చట్లే ముచ్చట్లు!',
  ),
  ('Naluguru emanukuntaro ani bhayapadaku!', 'నలుగురు ఏమనుకుంటారో అని భయపడకు!'),
  (
    'Pancha bhakshyalu ready, plate ekkada?',
    'పంచ భక్ష్యాలు రెడీ, ప్లేట్ ఎక్కడ?',
  ),
  ('Sixer kottu maava!', 'సిక్సర్ కొట్టు మావా!'),
  (
    'Edu kondala vaada, okka number ivvu saami!',
    'ఏడు కొండలవాడా, ఒక్క నంబర్ ఇవ్వు సామీ!',
  ),
  ('Ashta kashtalu, ayina navvulu!', 'అష్ట కష్టాలు, అయినా నవ్వులు!'),
  (
    'Navarasalu mee mohamlo kanipistunnayi!',
    'నవరసాలు మీ మొహంలో కనిపిస్తున్నాయి!',
  ),
  ('Padi mandi unte pandage!', 'పది మంది ఉంటే పండగే!'),
  // 11 to 20
  ('Rendu karralu, okate godava!', 'రెండు కర్రలు, ఒకటే గొడవ!'),
  (
    'Pannendu gantalaindi, inka nidra levaleda?',
    'పన్నెండు గంటలైంది, ఇంకా నిద్ర లేవలేదా?',
  ),
  ('Padamoodu ante bhayama? Nenunna ga!', 'పదమూడు అంటే భయమా? నేనున్నాగా!'),
  (
    'February 14, single aa? Tambola aadu!',
    'ఫిబ్రవరి పద్నాలుగు, సింగిలా? తంబోలా ఆడు!',
  ),
  ('August 15, jenda pandaga!', 'ఆగస్టు పదిహేను, జెండా పండగ!'),
  ('Padaharella vayasu, pichi manasu!', 'పదహారేళ్ళ వయసు, పిచ్చి మనసు!'),
  (
    'Padihedu saarlu cheppa, phone pakkana pettu!',
    'పదిహేడు సార్లు చెప్పా, ఫోన్ పక్కన పెట్టు!',
  ),
  (
    'Vote vachindi, buddhi eppudu vastundi?',
    'ఓటు వచ్చింది, బుద్ధి ఎప్పుడు వస్తుంది?',
  ),
  ('Iravai ki inka okkate thakkuva!', 'ఇరవైకి ఇంకా ఒక్కటే తక్కువ!'),
  ('T20 match, last over tension!', 'టీ ట్వంటీ మ్యాచ్, లాస్ట్ ఓవర్ టెన్షన్!'),
  // 21 to 30
  ('Iravai okati, topi tho salute okati!', 'ఇరవై ఒకటి, టోపీతో సెల్యూట్ ఒకటి!'),
  ('Rendu baathulu, quack quack!', 'రెండు బాతులు, క్వాక్ క్వాక్!'),
  (
    'Iravai moodu, pakkodi ticket choodaku choodu!',
    'ఇరవై మూడు, పక్కోడి టికెట్ చూడకు చూడు!',
  ),
  ('24 gantalu phone lo ne na?', 'ఇరవై నాలుగు గంటలూ ఫోన్ లోనేనా?'),
  ('Silver jubilee, cinema super hit!', 'సిల్వర్ జూబిలీ, సినిమా సూపర్ హిట్!'),
  ('January 26, parade start!', 'జనవరి ఇరవై ఆరు, పరేడ్ స్టార్ట్!'),
  ('Iravai edu, raakapothe edu!', 'ఇరవై ఏడు, రాకపోతే ఏడు!'),
  ('Iravai enimidi, EMI kattara mari?', 'ఇరవై ఎనిమిది, ఈఎంఐ కట్టారా మరి?'),
  (
    'February 29, naalugellakosari birthday!',
    'ఫిబ్రవరి ఇరవై తొమ్మిది, నాలుగేళ్ళకోసారి బర్త్ డే!',
  ),
  ('Muppai vachaka mokaalla noppulu!', 'ముప్పై వచ్చాక మోకాళ్ళ నొప్పులు!'),
  // 31 to 40
  (
    'December 31, diet repati nunchi!',
    'డిసెంబర్ ముప్పై ఒకటి, డైట్ రేపటి నుంచి!',
  ),
  (
    'Muppai rendu pallu, anni choopinchaku!',
    'ముప్పై రెండు పళ్ళు, అన్నీ చూపించకు!',
  ),
  ('Moodu moodu, mucchataina jodu!', 'మూడు మూడు, ముచ్చటైన జోడు!'),
  ('Muppai naalugu, konchem aagu!', 'ముప్పై నాలుగు, కొంచెం ఆగు!'),
  (
    'Pass marks vachesay, party eppudu?',
    'పాస్ మార్కులు వచ్చేశాయ్, పార్టీ ఎప్పుడు?',
  ),
  ('Muppai aaru, chai lo biscuit jaaru!', 'ముప్పై ఆరు, చాయ్ లో బిస్కెట్ జారు!'),
  (
    'Muppai edu, fridge lo emundo choodu!',
    'ముప్పై ఏడు, ఫ్రిజ్ లో ఏముందో చూడు!',
  ),
  (
    'Muppai enimidi, biryani ekkada undi?',
    'ముప్పై ఎనిమిది, బిర్యానీ ఎక్కడ ఉంది?',
  ),
  ('Muppai tommidi, nidra vastondi!', 'ముప్పై తొమ్మిది, నిద్ర వస్తోంది!'),
  ('Nalabhai lo kooda naughty ne!', 'నలభైలో కూడా నాటీనే!'),
  // 41 to 50
  ('Nalabhai okati, inko cup tea okati!', 'నలభై ఒకటి, ఇంకో కప్పు టీ ఒకటి!'),
  (
    'Nalabhai rendu, laddoolu kavala rendu?',
    'నలభై రెండు, లడ్డూలు కావాలా రెండు?',
  ),
  (
    'Nalabhai moodu, asalu scene ippudu choodu!',
    'నలభై మూడు, అసలు సీన్ ఇప్పుడు చూడు!',
  ),
  (
    'Naalugu naalugu, nuvvu konchem jarugu!',
    'నాలుగు నాలుగు, నువ్వు కొంచెం జరుగు!',
  ),
  ('45 degreelu, enda mandipotondi!', 'నలభై ఐదు డిగ్రీలు, ఎండ మండిపోతోంది!'),
  ('Nalabhai aaru, auto lo meter vesaru!', 'నలభై ఆరు, ఆటోలో మీటర్ వేశారు!'),
  (
    'Nalabhai edu, ammamma pilustondi choodu!',
    'నలభై ఏడు, అమ్మమ్మ పిలుస్తోంది చూడు!',
  ),
  (
    'Nalabhai enimidi, traffic jam aindi!',
    'నలభై ఎనిమిది, ట్రాఫిక్ జామ్ అయింది!',
  ),
  ('Okka run lo half century miss!', 'ఒక్క రన్ లో హాఫ్ సెంచరీ మిస్!'),
  ('Half century, bat paiki ettu!', 'హాఫ్ సెంచరీ, బ్యాట్ పైకి ఎత్తు!'),
  // 51 to 60
  ('Pelli chadivimpulu, yabhai okati!', 'పెళ్ళి చదివింపులు, యాభై ఒకటి!'),
  ('Pekalo mukkalu, yabhai rendu!', 'పేకలో ముక్కలు, యాభై రెండు!'),
  (
    'Yabhai moodu, joker kooda vachadu choodu!',
    'యాభై మూడు, జోకర్ కూడా వచ్చాడు చూడు!',
  ),
  (
    'Yabhai naalugu, WiFi password adugu!',
    'యాభై నాలుగు, వైఫై పాస్ వర్డ్ అడుగు!',
  ),
  ('Aidu aidu, high five kottu!', 'ఐదు ఐదు, హై ఫైవ్ కొట్టు!'),
  ('Yabhai aaru, bhojanalu vaddincharu!', 'యాభై ఆరు, భోజనాలు వడ్డించారు!'),
  (
    'Yabhai edu, serial lo malli edupu choodu!',
    'యాభై ఏడు, సీరియల్ లో మళ్ళీ ఏడుపు చూడు!',
  ),
  (
    'Yabhai enimidi, retirement daggara padindi!',
    'యాభై ఎనిమిది, రిటైర్మెంట్ దగ్గర పడింది!',
  ),
  (
    'Yabhai tommidi, last minute lo bus dorikindi!',
    'యాభై తొమ్మిది, లాస్ట్ మినిట్ లో బస్ దొరికింది!',
  ),
  (
    'Shashtipoorti, thathayya ki malli pelli!',
    'షష్టిపూర్తి, తాతయ్యకి మళ్ళీ పెళ్ళి!',
  ),
  // 61 to 70
  ('Aravai okati, thathayya step okati!', 'అరవై ఒకటి, తాతయ్య స్టెప్ ఒకటి!'),
  (
    'Aravai rendu, pulihora packetlu rendu!',
    'అరవై రెండు, పులిహోర ప్యాకెట్లు రెండు!',
  ),
  (
    'Aravai moodu, WhatsApp status choodu!',
    'అరవై మూడు, వాట్సాప్ స్టేటస్ చూడు!',
  ),
  (
    'Chess board lo gadulu, aravai naalugu!',
    'చెస్ బోర్డులో గడులు, అరవై నాలుగు!',
  ),
  (
    'Aravai aidu, pension vachindi, party ivvu!',
    'అరవై ఐదు, పెన్షన్ వచ్చింది, పార్టీ ఇవ్వు!',
  ),
  ('Aaru aaru, iddaru gurraka pettaru!', 'ఆరు ఆరు, ఇద్దరూ గురక పెట్టారు!'),
  (
    'Aravai edu, remote evari daggara undo choodu!',
    'అరవై ఏడు, రిమోట్ ఎవరి దగ్గర ఉందో చూడు!',
  ),
  ('Aravai enimidi, attagaru vachindi!', 'అరవై ఎనిమిది, అత్తగారు వచ్చింది!'),
  ('Atu itu tippina okate number!', 'అటు ఇటు తిప్పినా ఒకటే నంబర్!'),
  (
    '70 MM screen, full scope cinema!',
    'సెవెంటీ ఎంఎం స్క్రీన్, ఫుల్ స్కోప్ సినిమా!',
  ),
  // 71 to 80
  (
    'Debbai okati, interval lo popcorn okati!',
    'డెబ్బై ఒకటి, ఇంటర్వెల్ లో పాప్ కార్న్ ఒకటి!',
  ),
  (
    'Debbai rendu, mirchi bajji pettu rendu!',
    'డెబ్బై రెండు, మిర్చి బజ్జీ పెట్టు రెండు!',
  ),
  ('Debbai moodu, hero entry choodu!', 'డెబ్బై మూడు, హీరో ఎంట్రీ చూడు!'),
  (
    'Debbai naalugu, villain ni konchem adugu!',
    'డెబ్బై నాలుగు, విలన్ ని కొంచెం అడుగు!',
  ),
  ('75 percent attendance unda?', 'డెబ్బై ఐదు పర్సెంట్ అటెండెన్స్ ఉందా?'),
  ('Debbai aaru, current teesesaru!', 'డెబ్బై ఆరు, కరెంట్ తీసేశారు!'),
  (
    'Edu edu, iddaru edustunnaru choodu!',
    'ఏడు ఏడు, ఇద్దరూ ఏడుస్తున్నారు చూడు!',
  ),
  (
    'Debbai enimidi, mass song vachindi!',
    'డెబ్బై ఎనిమిది, మాస్ సాంగ్ వచ్చింది!',
  ),
  (
    'Debbai tommidi, climax daggara padindi!',
    'డెబ్బై తొమ్మిది, క్లైమాక్స్ దగ్గర పడింది!',
  ),
  ('Enabhai lo bamma breakdance!', 'ఎనభైలో బామ్మ బ్రేక్ డాన్స్!'),
  // 81 to 90
  ('Enabhai okati, avakaya jaadi okati!', 'ఎనభై ఒకటి, ఆవకాయ జాడీ ఒకటి!'),
  (
    'Enabhai rendu, kalla jodu netthi meede undi!',
    'ఎనభై రెండు, కళ్ళజోడు నెత్తి మీదే ఉంది!',
  ),
  (
    'World Cup gelichina year, enabhai moodu!',
    'వరల్డ్ కప్ గెలిచిన ఇయర్, ఎనభై మూడు!',
  ),
  (
    'Enabhai naalugu, oopiri pattuko, aagu!',
    'ఎనభై నాలుగు, ఊపిరి పట్టుకో, ఆగు!',
  ),
  (
    'Enabhai aidu, evaro kottesela unnaru!',
    'ఎనభై ఐదు, ఎవరో కొట్టేసేలా ఉన్నారు!',
  ),
  (
    'Enabhai aaru, nidra poyina vallu levaru!',
    'ఎనభై ఆరు, నిద్రపోయిన వాళ్ళు లేవరు!',
  ),
  (
    'Enabhai edu, tissue paper ekkado choodu!',
    'ఎనభై ఏడు, టిష్యూ పేపర్ ఎక్కడో చూడు!',
  ),
  ('Rendu gummadikayalu, pakka pakkane!', 'రెండు గుమ్మడికాయలు, పక్క పక్కనే!'),
  (
    'Enabhai tommidi, okka adugu dooram lo undi!',
    'ఎనభై తొమ్మిది, ఒక్క అడుగు దూరంలో ఉంది!',
  ),
  (
    'Tombhai! Theatre full, ticketlu aipoyay!',
    'తొంభై! థియేటర్ ఫుల్, టికెట్లు అయిపోయాయ్!',
  ),
];
