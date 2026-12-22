# What's New for version 2.1.1, all 39 locales: a plan from the resolution
# calculator on the website becomes habits in the app.
# House rule: no dashes as punctuation anywhere.
#   python3 tool/store_texts/v2/notes_211.py   writes ios/fastlane/metadata/<locale>/release_notes.txt
import os

_EN = """New for the New Year: bring your resolutions straight into Pixi.

Plan them with the resolution calculator on the Pixi website, then open your plan in the app. Your habits are set up with rhythm and reminder, ready to tick off."""

NOTES = {
    "en-US": _EN, "en-GB": _EN, "en-AU": _EN, "en-CA": _EN,
    "de-DE": """Neu zum Jahresstart: Hol deine Vorsätze direkt in Pixi.

Plane sie mit dem Vorsätze-Rechner auf der Pixi-Website und öffne deinen Plan in der App. Deine Gewohnheiten sind mit Rhythmus und Erinnerung angelegt, du kannst sofort abhaken.""",
    "fr-FR": """Nouveau pour la nouvelle année : importez vos résolutions directement dans Pixi.

Préparez-les avec le calculateur de résolutions sur le site de Pixi, puis ouvrez votre plan dans l'app. Vos habitudes sont créées avec leur rythme et leur rappel, prêtes à être cochées.""",
    "fr-CA": """Nouveau pour la nouvelle année : importez vos résolutions directement dans Pixi.

Préparez-les avec le calculateur de résolutions sur le site de Pixi, puis ouvrez votre plan dans l'appli. Vos habitudes sont créées avec leur rythme et leur rappel, prêtes à être cochées.""",
    "es-ES": """Novedad para el año nuevo: lleva tus propósitos directamente a Pixi.

Planifícalos con la calculadora de propósitos de la web de Pixi y abre tu plan en la app. Tus hábitos quedan creados con su ritmo y su recordatorio, listos para marcar.""",
    "es-MX": """Novedad para el año nuevo: lleva tus propósitos directamente a Pixi.

Planéalos con la calculadora de propósitos del sitio web de Pixi y abre tu plan en la app. Tus hábitos quedan creados con su ritmo y su recordatorio, listos para marcar.""",
    "it": """Novità per l'anno nuovo: porta i tuoi buoni propositi direttamente in Pixi.

Pianificali con il calcolatore dei propositi sul sito di Pixi, poi apri il tuo piano nell'app. Le tue abitudini sono già create con ritmo e promemoria, pronte da spuntare.""",
    "pt-BR": """Novidade para o ano novo: leve suas resoluções direto para o Pixi.

Planeje com a calculadora de resoluções no site do Pixi e abra seu plano no app. Seus hábitos já ficam criados com ritmo e lembrete, prontos para marcar.""",
    "pt-PT": """Novidade para o ano novo: leva as tuas resoluções diretamente para o Pixi.

Planeia com a calculadora de resoluções no site do Pixi e abre o teu plano na app. Os teus hábitos ficam criados com ritmo e lembrete, prontos a assinalar.""",
    "nl-NL": """Nieuw voor het nieuwe jaar: zet je goede voornemens direct in Pixi.

Plan ze met de voornemenscalculator op de website van Pixi en open je plan in de app. Je gewoontes staan klaar met ritme en herinnering, je kunt meteen afvinken.""",
    "ca": """Novetat per a l'any nou: porta els teus propòsits directament a Pixi.

Planifica'ls amb la calculadora de propòsits del web de Pixi i obre el teu pla a l'app. Els teus hàbits queden creats amb el ritme i el recordatori, a punt per marcar.""",
    "sv": """Nytt inför det nya året: ta med dina nyårslöften direkt till Pixi.

Planera dem med löfteskalkylatorn på Pixis webbplats och öppna din plan i appen. Dina vanor är skapade med rytm och påminnelse, redo att bocka av.""",
    "da": """Nyt til det nye år: tag dine nytårsforsætter direkte med i Pixi.

Planlæg dem med forsætberegneren på Pixis hjemmeside, og åbn din plan i appen. Dine vaner er oprettet med rytme og påmindelse, klar til at blive krydset af.""",
    "no": """Nytt til det nye året: ta nyttårsforsettene dine rett inn i Pixi.

Planlegg dem med forsettkalkulatoren på nettsiden til Pixi, og åpne planen i appen. Vanene dine er opprettet med rytme og påminnelse, klare til å krysses av.""",
    "fi": """Uutta uudelle vuodelle: tuo uudenvuodenlupauksesi suoraan Pixiin.

Suunnittele ne Pixin verkkosivun lupauslaskurilla ja avaa suunnitelma sovelluksessa. Tapasi ovat valmiina rytmin ja muistutuksen kanssa, voit alkaa merkitä niitä heti.""",
    "pl": """Nowość na nowy rok: przenieś swoje postanowienia prosto do Pixi.

Zaplanuj je w kalkulatorze postanowień na stronie Pixi i otwórz plan w aplikacji. Twoje nawyki są już utworzone z rytmem i przypomnieniem, gotowe do odhaczania.""",
    "cs": """Novinka na nový rok: přeneste svá předsevzetí rovnou do Pixi.

Naplánujte si je v kalkulačce předsevzetí na webu Pixi a otevřete svůj plán v aplikaci. Návyky máte vytvořené i s rytmem a připomenutím, stačí odškrtávat.""",
    "sk": """Novinka na nový rok: preneste svoje predsavzatia rovno do Pixi.

Naplánujte si ich v kalkulačke predsavzatí na webe Pixi a otvorte svoj plán v aplikácii. Návyky máte vytvorené aj s rytmom a pripomienkou, stačí odškrtávať.""",
    "hu": """Újdonság az új évre: hozd át a fogadalmaidat egyenesen a Pixibe.

Tervezd meg őket a Pixi weboldalán található fogadalomkalkulátorral, majd nyisd meg a tervedet az appban. A szokásaid ritmussal és emlékeztetővel együtt elkészülnek, már pipálhatod is őket.""",
    "ro": """Noutate pentru noul an: adu-ți rezoluțiile direct în Pixi.

Planifică-le cu calculatorul de rezoluții de pe site-ul Pixi, apoi deschide planul în aplicație. Obiceiurile tale sunt create cu ritm și memento, gata de bifat.""",
    "hr": """Novo za novu godinu: prenesi svoje novogodišnje odluke ravno u Pixi.

Isplaniraj ih pomoću kalkulatora odluka na web stranici Pixija i otvori svoj plan u aplikaciji. Tvoje su navike stvorene s ritmom i podsjetnikom, spremne za označavanje.""",
    "el": """Νέο για τη νέα χρονιά: φέρε τους στόχους σου κατευθείαν στο Pixi.

Σχεδίασέ τους με τον υπολογιστή στόχων στον ιστότοπο του Pixi και άνοιξε το πλάνο σου στην εφαρμογή. Οι συνήθειές σου δημιουργούνται με ρυθμό και υπενθύμιση, έτοιμες να τις σημειώνεις.""",
    "tr": """Yeni yıl için yeni: yeni yıl kararlarını doğrudan Pixi'ye taşı.

Pixi web sitesindeki karar hesaplayıcısıyla planla, sonra planını uygulamada aç. Alışkanlıkların ritmi ve hatırlatıcısıyla hazır, hemen işaretlemeye başlayabilirsin.""",
    "ru": """Новое к новому году: перенесите свои новогодние обещания прямо в Pixi.

Составьте план в калькуляторе обещаний на сайте Pixi и откройте его в приложении. Привычки уже созданы с ритмом и напоминанием, остаётся только отмечать.""",
    "uk": """Нове до нового року: перенесіть свої новорічні обіцянки просто в Pixi.

Складіть план у калькуляторі обіцянок на сайті Pixi та відкрийте його в застосунку. Звички вже створено з ритмом і нагадуванням, залишається лише відмічати.""",
    "ar-SA": """جديد للعام الجديد: انقل قراراتك للعام الجديد مباشرة إلى Pixi.

خطّط لها بحاسبة القرارات على موقع Pixi ثم افتح خطتك في التطبيق. عاداتك جاهزة مع الإيقاع والتذكير، وما عليك إلا وضع العلامة.""",
    "he": """חדש לשנה החדשה: מעבירים את ההחלטות לשנה החדשה ישר אל Pixi.

מתכננים אותן במחשבון ההחלטות באתר של Pixi ופותחים את התוכנית באפליקציה. ההרגלים כבר מוגדרים עם קצב ותזכורת, מוכנים לסימון.""",
    "hi": """नए साल के लिए नया: अपने नए साल के संकल्प सीधे Pixi में लाएँ।

Pixi की वेबसाइट पर संकल्प कैलकुलेटर से योजना बनाएँ, फिर उसे ऐप में खोलें। आपकी आदतें लय और रिमाइंडर के साथ तैयार मिलती हैं, बस टिक करना शुरू करें।""",
    "th": """ใหม่รับปีใหม่: นำเป้าหมายปีใหม่ของคุณเข้ามาใน Pixi ได้โดยตรง

วางแผนด้วยเครื่องคำนวณเป้าหมายบนเว็บไซต์ของ Pixi แล้วเปิดแผนในแอป นิสัยของคุณจะถูกสร้างพร้อมจังหวะและการเตือน พร้อมให้ติ๊กได้ทันที""",
    "vi": """Mới cho năm mới: đưa các mục tiêu năm mới của bạn thẳng vào Pixi.

Lên kế hoạch bằng công cụ tính mục tiêu trên trang web của Pixi, rồi mở kế hoạch trong ứng dụng. Các thói quen được tạo sẵn với nhịp độ và lời nhắc, chỉ cần đánh dấu.""",
    "id": """Baru untuk tahun baru: bawa resolusimu langsung ke Pixi.

Rencanakan dengan kalkulator resolusi di situs web Pixi, lalu buka rencanamu di aplikasi. Kebiasaanmu sudah dibuat lengkap dengan ritme dan pengingat, siap dicentang.""",
    "ms": """Baharu untuk tahun baharu: bawa azam anda terus ke dalam Pixi.

Rancang dengan kalkulator azam di laman web Pixi, kemudian buka pelan anda dalam aplikasi. Tabiat anda sudah disediakan dengan rentak dan peringatan, sedia untuk ditanda.""",
    "ja": """新年に向けた新機能：新年の目標をそのままPixiに取り込めます。

PixiのWebサイトにある目標計算ツールで計画を立て、アプリでプランを開いてください。習慣はペースとリマインダー付きで作成され、すぐにチェックを始められます。""",
    "ko": """새해를 위한 새 기능: 새해 결심을 Pixi로 바로 가져오세요.

Pixi 웹사이트의 결심 계산기로 계획을 세운 뒤 앱에서 플랜을 열어 보세요. 습관이 주기와 알림까지 설정된 채로 만들어져 바로 체크할 수 있어요.""",
    "zh-Hans": """新年新功能：把你的新年计划直接带进 Pixi。

在 Pixi 网站上用新年计划计算器做好规划，然后在 App 中打开你的计划。习惯会连同频率和提醒一起创建好，马上就能打卡。""",
    "zh-Hant": """新年新功能：把你的新年計畫直接帶進 Pixi。

在 Pixi 網站上用新年計畫計算機做好規劃，然後在 App 中打開你的計畫。習慣會連同頻率和提醒一起建立好，馬上就能打卡。""",
}

if __name__ == '__main__':
    root = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..')) + '/ios/fastlane/metadata/'
    locales = sorted(d for d in os.listdir(root) if os.path.isdir(root + d))
    assert set(locales) == set(NOTES), set(locales) ^ set(NOTES)
    for loc in locales:
        t = NOTES[loc]
        assert '–' not in t and '—' not in t and ' - ' not in t and len(t) < 4000, loc
        open(root + loc + '/release_notes.txt', 'w', encoding='utf-8').write(t + '\n')
    print(len(locales), 'release notes written')
