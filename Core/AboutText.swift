import Foundation

/// The About page and the privacy text, word for word from sections 12 and 15 of the build document.
struct AboutSection: Equatable {
    enum Block: Equatable { case text(String), bullet(String), step(String) }
    let heading: String
    let blocks: [Block]
}

enum AboutText {
    static func sections(_ lang: AppLanguage) -> [AboutSection] { lang == .am ? amharic : english }
    /// The privacy text with the app name and the support address filled in.
    static func privacy(_ lang: AppLanguage) -> String {
        (lang == .am ? privacyAm : privacyEn)
            .replacingOccurrences(of: "[App name]", with: AppConfig.appName)
            .replacingOccurrences(of: "[የመተግበሪያው ስም]", with: AppConfig.appName)
            .replacingOccurrences(of: "[support email]", with: AppConfig.supportEmail)
    }
    /// A line of the About page with the support address filled in.
    static func filled(_ s: String) -> String { s.replacingOccurrences(of: "[support email]", with: AppConfig.supportEmail) }

    static let privacyEn = "[App name] does not collect, store or share any personal information. The app works offline. Your settings, your favorite names and your days of prayer are saved only on your device. The app has no account, no advertising and no tracking. Purchases are handled by Apple, and we never see your payment details. A music file you choose stays on your device. Questions: [support email]."
    static let privacyAm = "[የመተግበሪያው ስም] ማንኛውንም የግል መረጃ አይሰበስብም፥ አያስቀምጥም፥ ለሌላም አያጋራም። መተግበሪያው ያለ ኢንተርኔት ይሠራል። ቅንብሮችዎ፥ የሚወዷቸው ስሞችና የጸሎት ቀናትዎ በስልክዎ ላይ ብቻ ይቀመጣሉ። መለያ፥ ማስታወቂያም ሆነ ክትትል የለውም። ግዢዎች በApple በኩል ይከናወናሉ፤ የክፍያ መረጃዎን አናይም። የመረጡት የሙዚቃ ፋይል በስልክዎ ላይ ይቆያል። ጥያቄ ካለዎት፦ [support email]።"

    static let english: [AboutSection] = [
        AboutSection(heading: "Welcome", blocks: [
            .text("This app helps you pray and meditate on the names of Jesus Christ. Press Play, hear each name in the language of the old book it comes from, say it slowly, then hear what it means."),
            .text("The app holds 632 names, titles and signs, gathered from the Bible, the early church, the prayers of the church and other old books."),
        ]),
        AboutSection(heading: "What the Bible says about his name", blocks: [
            .text("For two thousand years Christians have prayed the name of Jesus. Each line below is a short summary of a verse. Open your Bible at the verse to read the full words."),
            .bullet("Matthew 1:21. He is given the name Jesus because he will save his people from their sins."),
            .bullet("Philippians 2:9-11. God gave him the name that is above every name, and at the name of Jesus every knee will bow."),
            .bullet("Acts 4:12. There is no other name under heaven by which we are saved."),
            .bullet("John 14:13-14. Jesus says that whatever we ask in his name he will do, so that the Father is glorified in the Son."),
            .bullet("John 16:24. He tells his followers to ask in his name and receive, so that their joy may be full."),
            .bullet("Mark 16:17-18. Jesus says these signs will go with those who believe: in his name they will cast out demons, and they will lay hands on the sick, and the sick will recover."),
            .bullet("Luke 10:17. The disciples he sent out return with joy and say that even the demons obey them in his name."),
            .bullet("Acts 3:6 and 3:16. Peter tells a man who cannot walk to rise in the name of Jesus Christ of Nazareth, and says that faith in his name made the man strong."),
            .bullet("Acts 16:18. Paul commands a spirit to leave in the name of Jesus Christ, and it leaves."),
            .bullet("Proverbs 18:10. The name of the LORD is a strong tower. The righteous run to it and are safe."),
            .bullet("Romans 10:13. Everyone who calls on the name of the Lord will be saved."),
            .bullet("Matthew 18:20. Where two or three gather in his name, he is there among them."),
            .bullet("Colossians 3:17. Whatever we do, in word or in deed, we are to do in the name of the Lord Jesus, giving thanks."),
            .bullet("John 20:31. By believing, we have life in his name."),
        ]),
        AboutSection(heading: "How this prayer helps you", blocks: [
            .bullet("You have a quiet time with God every day, even when you only have five minutes."),
            .bullet("You learn the names of Jesus by heart, each with its meaning and the book where it is written."),
            .bullet("Saying a name slowly, again and again, helps the mind grow still and stay with God."),
            .bullet("You hear the names in the languages the first Christians wrote them in: Hebrew, Greek, Ge'ez and more."),
            .bullet("You can pray anywhere: at home, on a walk, on the road, or before you sleep."),
        ]),
        AboutSection(heading: "How to pray with this app", blocks: [
            .step("Press Play to hear all the names in order, or choose one category."),
            .step("Listen to the name. Each time the soft bell sounds, say the name softly or in your heart."),
            .step("Listen to the meaning. Then the next name begins."),
            .step("Choose how many times to repeat each name. Choose Listen only to hear the names without repeating."),
            .step("If you like, choose to hear the names in your own language only."),
            .step("Tap a name to read its history and the book where it is written."),
            .step("Add soft music if it helps you pray, or pray in silence. Set the timer when you pray before sleep."),
        ]),
        AboutSection(heading: "Where the names come from", blocks: [
            .text("Every name shows the book it comes from."),
            .bullet("The Bible and its ancient translations: 184 entries. Four more Arabic names come from the Qur'an."),
            .bullet("Early church writers, AD 100 to 630: 105 entries."),
            .bullet("Prayers and hymns of the church: 42 entries."),
            .bullet("Other old books, such as Arde'et, Lefafa Sedeq and the Prayer of Peter: 297 entries."),
        ]),
        AboutSection(heading: "The two badges", blocks: [
            .text("When you open a name, a badge shows where it is written. A check mark with the words Verified source means the name is confirmed to be written in the old book shown beside it, such as the Bible, the early church writers and the prayers of the church. 335 names carry this badge."),
            .text("A small book with the words Old book source means the name was found in an old book outside the Bible and the public prayers of the church. The book is named beside it. 297 names carry this badge."),
        ]),
        AboutSection(heading: "Names from other old books", blocks: [
            .text("These names were gathered from old books such as Arde'et, Lefafa Sedeq and the Prayer of Peter. Most of them are in their own category at the end, and each one names its book. When a book gives no meaning for a name, the app says that the meaning is unknown and tells you where the name was found."),
            .text("If you wish to pray only the names with a verified source, choose that in the settings."),
        ]),
        AboutSection(heading: "Languages and reading", blocks: [
            .text("The names are written in the letters of their own language. The line under each name shows how to read it, using plain letters for the nearest sound."),
            .text("Some old names are read from their Latin letters, the way an English reader would say them."),
        ]),
        AboutSection(heading: "Your privacy", blocks: [
            .text("The app works offline. Your settings and your favorite names stay on your phone. You can use the app without an account, and it is free of ads."),
        ]),
        AboutSection(heading: "Thanks", blocks: [
            .text("The names were gathered from the Bible and from old books written in Hebrew, Greek, Ge'ez, Coptic, Syriac, Latin and Arabic. The letters are drawn with the Noto fonts. We are glad to hear from you: [support email]"),
        ]),
    ]

    static let amharic: [AboutSection] = [
        AboutSection(heading: "እንኳን ደህና መጡ", blocks: [
            .text("ይህ መተግበሪያ በኢየሱስ ክርስቶስ ስሞች ለመጸለይና ለማሰላሰል ይረዳዎታል። «አጫውት»ን ይጫኑ፤ እያንዳንዱን ስም በተጻፈበት ጥንታዊ መጽሐፍ ቋንቋ ያድምጡ፤ ቀስ ብለው ይድገሙት፤ ከዚያም ትርጉሙን ይስሙ።"),
            .text("መተግበሪያው ከመጽሐፍ ቅዱስ፥ ከጥንት ቤተ ክርስቲያን፥ ከቤተ ክርስቲያን ጸሎቶችና ከሌሎች ጥንታዊ መጻሕፍት የተሰበሰቡ 632 ስሞች፥ መጠሪያዎችና ምልክቶች ይዟል።"),
        ]),
        AboutSection(heading: "መጽሐፍ ቅዱስ ስለ ስሙ የሚለው", blocks: [
            .text("ክርስቲያኖች ለሁለት ሺህ ዓመታት የኢየሱስን ስም ሲጠሩ ኖረዋል። ከታች ያለው እያንዳንዱ መስመር የአንድ ጥቅስ አጭር ማጠቃለያ ነው፤ ሙሉ ቃሉን ለማንበብ መጽሐፍ ቅዱስዎን በተጠቀሰው ጥቅስ ይክፈቱ።"),
            .bullet("ማቴዎስ 1፥21። ሕዝቡን ከኃጢአታቸው ስለሚያድናቸው ኢየሱስ የሚል ስም ተሰጠው።"),
            .bullet("ፊልጵስዩስ 2፥9-11። እግዚአብሔር ከስም ሁሉ በላይ የሆነውን ስም ሰጠው፤ በኢየሱስ ስም ጉልበት ሁሉ ይንበረከካል።"),
            .bullet("የሐዋርያት ሥራ 4፥12። የምንድንበት ሌላ ስም ከሰማይ በታች አልተሰጠም።"),
            .bullet("ዮሐንስ 14፥13-14። ኢየሱስ በስሙ የምንለምነውን ሁሉ እንደሚያደርግ ይናገራል፤ ይህም አብ በወልድ እንዲከበር ነው።"),
            .bullet("ዮሐንስ 16፥24። ደስታቸው ፍጹም እንዲሆን ተከታዮቹ በስሙ እንዲለምኑና እንዲቀበሉ ይነግራቸዋል።"),
            .bullet("ማርቆስ 16፥17-18። ኢየሱስ የሚያምኑትን እነዚህ ምልክቶች እንደሚከተሏቸው ይናገራል፦ በስሙ አጋንንትን ያወጣሉ፤ እጃቸውን በድውዮች ላይ ይጭናሉ፥ ድውዮቹም ይድናሉ።"),
            .bullet("ሉቃስ 10፥17። የላካቸው ደቀ መዛሙርት በደስታ ተመልሰው አጋንንት እንኳ በስሙ እንደሚገዙላቸው ይናገራሉ።"),
            .bullet("የሐዋርያት ሥራ 3፥6 እና 3፥16። ጴጥሮስ መራመድ የማይችለውን ሰው በናዝሬቱ በኢየሱስ ክርስቶስ ስም እንዲነሣ ይነግረዋል፤ በስሙ ማመን ሰውየውን እንዳጸናውም ይናገራል።"),
            .bullet("የሐዋርያት ሥራ 16፥18። ጳውሎስ መንፈሱ በኢየሱስ ክርስቶስ ስም እንዲወጣ ያዝዘዋል፤ መንፈሱም ይወጣል።"),
            .bullet("ምሳሌ 18፥10። የእግዚአብሔር ስም ጠንካራ ግንብ ነው፤ ጻድቃን ወደ እርሱ ሮጠው በሰላም ይጠበቃሉ።"),
            .bullet("ሮሜ 10፥13። የጌታን ስም የሚጠራ ሁሉ ይድናል።"),
            .bullet("ማቴዎስ 18፥20። ሁለት ወይም ሦስት በስሙ በሚሰበሰቡበት እርሱ በመካከላቸው አለ።"),
            .bullet("ቆላስይስ 3፥17። በቃልም ሆነ በሥራ የምናደርገውን ሁሉ እያመሰገንን በጌታ በኢየሱስ ስም እንድናደርግ ይነግረናል።"),
            .bullet("ዮሐንስ 20፥31። በማመን በስሙ ሕይወት ይኖረናል።"),
        ]),
        AboutSection(heading: "ይህ ጸሎት እንዴት ይረዳዎታል", blocks: [
            .bullet("በየቀኑ ከእግዚአብሔር ጋር ጸጥ ያለ ጊዜ ያገኛሉ፤ አምስት ደቂቃ ብቻ ቢኖርዎትም።"),
            .bullet("የኢየሱስን ስሞች ከትርጉማቸውና ከተጻፉበት መጽሐፍ ጋር በቃልዎ ይይዛሉ።"),
            .bullet("አንድን ስም ቀስ ብሎ ደጋግሞ መጥራት አእምሮ እንዲረጋጋና ከእግዚአብሔር ጋር እንዲቆይ ይረዳል።"),
            .bullet("ስሞቹን የመጀመሪያዎቹ ክርስቲያኖች በጻፉባቸው ቋንቋዎች ይሰማሉ፦ በዕብራይስጥ፥ በግሪክ፥ በግዕዝና በሌሎችም።"),
            .bullet("በየትኛውም ቦታ መጸለይ ይችላሉ፦ በቤት፥ በእግር ጉዞ፥ በመንገድ ላይ ወይም ከመተኛትዎ በፊት።"),
        ]),
        AboutSection(heading: "በዚህ መተግበሪያ እንዴት እንደሚጸልዩ", blocks: [
            .step("ሁሉንም ስሞች በቅደም ተከተል ለመስማት «አጫውት»ን ይጫኑ፤ ወይም አንድ ምድብ ይምረጡ።"),
            .step("ስሙን ያድምጡ። ለስላሳው ደወል በተሰማ ቍጥር ስሙን በቀስታ ወይም በልብዎ ይድገሙት።"),
            .step("ትርጉሙን ያድምጡ። ከዚያ ቀጣዩ ስም ይጀምራል።"),
            .step("እያንዳንዱን ስም ስንት ጊዜ እንደሚደግሙ ይምረጡ። ሳይደግሙ ለመስማት «ማዳመጥ ብቻ»ን ይምረጡ።"),
            .step("ከፈለጉ ስሞቹን በራስዎ ቋንቋ ብቻ ለመስማት ይምረጡ።"),
            .step("ታሪኩንና የተጻፈበትን መጽሐፍ ለማንበብ ስሙን ይንኩ።"),
            .step("ለጸሎትዎ የሚረዳ ከሆነ ለስላሳ ሙዚቃ ይጨምሩ፤ ወይም በጸጥታ ይጸልዩ። ከእንቅልፍ በፊት ሲጸልዩ የሰዓት ቆጣሪውን ያስተካክሉ።"),
        ]),
        AboutSection(heading: "ስሞቹ ከየት መጡ", blocks: [
            .text("እያንዳንዱ ስም የተገኘበትን መጽሐፍ ያሳያል።"),
            .bullet("መጽሐፍ ቅዱስና ጥንታዊ ትርጉሞቹ፦ 184 መዝገቦች። ተጨማሪ አራት የዐረብኛ ስሞች ከቁርኣን የተገኙ ናቸው።"),
            .bullet("የጥንት ቤተ ክርስቲያን ጸሐፊዎች፥ ከ100 እስከ 630 እ.ኤ.አ.፦ 105 መዝገቦች።"),
            .bullet("የቤተ ክርስቲያን ጸሎቶችና መዝሙሮች፦ 42 መዝገቦች።"),
            .bullet("ሌሎች ጥንታዊ መጻሕፍት፥ ለምሳሌ አርድእት፥ ልፋፈ ጽድቅና ጸሎተ ጴጥሮስ፦ 297 መዝገቦች።"),
        ]),
        AboutSection(heading: "ሁለቱ ምልክቶች", blocks: [
            .text("አንድን ስም ሲከፍቱ የተጻፈበትን ቦታ የሚያሳይ ምልክት ያያሉ። «የተረጋገጠ ምንጭ» የሚለው ምልክት ስሙ ከጎኑ በተጠቀሰው ጥንታዊ መጽሐፍ ውስጥ መጻፉ ተረጋግጧል ማለት ነው፤ ለምሳሌ በመጽሐፍ ቅዱስ፥ በጥንት ቤተ ክርስቲያን ጸሐፊዎች ወይም በቤተ ክርስቲያን ጸሎቶች። 335 ስሞች ይህ ምልክት አላቸው።"),
            .text("«የጥንት መጽሐፍ ምንጭ» የሚለው ምልክት ስሙ ከመጽሐፍ ቅዱስና ከቤተ ክርስቲያን ግልጽ ጸሎቶች ውጭ ባለ ጥንታዊ መጽሐፍ ውስጥ መገኘቱን ያሳያል፤ መጽሐፉ ከጎኑ ተጠቅሷል። 297 ስሞች ይህ ምልክት አላቸው።"),
        ]),
        AboutSection(heading: "የሌሎች ጥንታዊ መጻሕፍት ስሞች", blocks: [
            .text("እነዚህ ስሞች እንደ አርድእት፥ ልፋፈ ጽድቅና ጸሎተ ጴጥሮስ ካሉ ጥንታዊ መጻሕፍት የተሰበሰቡ ናቸው። አብዛኞቹ በመጨረሻ ባለው የራሳቸው ምድብ ውስጥ ይገኛሉ፤ እያንዳንዱም መጽሐፉን ይጠቅሳል። መጽሐፉ ለአንድ ስም ትርጉም ካልሰጠ መተግበሪያው ትርጉሙ እንደማይታወቅ ይናገራል፥ ስሙ የተገኘበትንም ቦታ ይነግርዎታል።"),
            .text("የተረጋገጠ ምንጭ ያላቸውን ስሞች ብቻ መጸለይ ከፈለጉ በቅንብሮች ውስጥ ይምረጡ።"),
        ]),
        AboutSection(heading: "ቋንቋዎችና አነባበብ", blocks: [
            .text("ስሞቹ በየራሳቸው ቋንቋ ፊደል ተጽፈዋል። ከስሙ በታች ያለው መስመር እንዴት እንደሚነበብ ያሳያል፤ ለድምፁ የቀረበውን አነባበብ በቀላል ፊደላት ይሰጣል።"),
            .text("አንዳንድ ጥንታዊ ስሞች ከላቲን ፊደላቸው፥ የእንግሊዝኛ አንባቢ በሚያነብበት መንገድ ይነበባሉ።"),
        ]),
        AboutSection(heading: "ግላዊነትዎ", blocks: [
            .text("መተግበሪያው ያለ ኢንተርኔት ይሠራል። ቅንብሮችዎና የሚወዷቸው ስሞች በስልክዎ ላይ ብቻ ይቀመጣሉ። ያለ መለያ መጠቀም ይችላሉ፤ ከማስታወቂያም ነጻ ነው።"),
        ]),
        AboutSection(heading: "ምስጋና", blocks: [
            .text("ስሞቹ ከመጽሐፍ ቅዱስና በዕብራይስጥ፥ በግሪክ፥ በግዕዝ፥ በቅብጥ፥ በሱርስት፥ በላቲንና በዐረብኛ ከተጻፉ ጥንታዊ መጻሕፍት ተሰብስበዋል። ፊደላቱ በNoto ቅርጸ ቁምፊዎች ተጽፈዋል። ሐሳብዎን ብንሰማ ደስ ይለናል፦ [support email]"),
        ]),
    ]
}
