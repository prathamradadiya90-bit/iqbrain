import 'app_phrases_extra.dart';

/// Multi-language localization helper covering the unified World Top 10 + India Top 10
/// languages (17 deduplicated languages) across KnowIQ? navigation, onboarding overview,
/// 10-chapter themed curriculum, 5-heart mechanics, social sharing, and IQ feedback.
abstract final class AppStrings {
  /// Deduplicated unified list combining World Top 10 (Ethnologue) and India Top 10 (Census).
  static const supportedLanguages = [
    (code: 'en', name: 'English', native: 'English', region: 'World Top 10'),
    (code: 'zh', name: 'Mandarin Chinese', native: '中文', region: 'World Top 10'),
    (code: 'hi', name: 'Hindi', native: 'हिन्दी', region: 'World & India Top 10'),
    (code: 'es', name: 'Spanish', native: 'Español', region: 'World Top 10'),
    (code: 'ar', name: 'Arabic', native: 'العربية', region: 'World Top 10'),
    (code: 'fr', name: 'French', native: 'Français', region: 'World Top 10'),
    (code: 'bn', name: 'Bengali', native: 'বাংলা', region: 'World & India Top 10'),
    (code: 'pt', name: 'Portuguese', native: 'Português', region: 'World Top 10'),
    (code: 'id', name: 'Indonesian', native: 'Bahasa Indonesia', region: 'World Top 10'),
    (code: 'ur', name: 'Urdu', native: 'اردو', region: 'World & India Top 10'),
    (code: 'mr', name: 'Marathi', native: 'मराठी', region: 'India Top 10'),
    (code: 'te', name: 'Telugu', native: 'తెలుగు', region: 'India Top 10'),
    (code: 'ta', name: 'Tamil', native: 'தமிழ்', region: 'India Top 10'),
    (code: 'gu', name: 'Gujarati', native: 'ગુજરાતી', region: 'India Top 10'),
    (code: 'kn', name: 'Kannada', native: 'ಕನ್ನಡ', region: 'India Top 10'),
    (code: 'or', name: 'Odia', native: 'ଓଡ଼ିଆ', region: 'India Top 10'),
    (code: 'ml', name: 'Malayalam', native: 'മലയാളം', region: 'India Top 10'),
  ];

  static ({String code, String name, String native, String region}) findLanguage(
      String code) {
    for (final lang in supportedLanguages) {
      if (lang.code == code) return lang;
    }
    return supportedLanguages.first;
  }

  /// Core localized UI phrase table across all 17 languages.
  static const Map<String, Map<String, String>> _phrases = {
    'Home': {
      'en': 'Home',
      'zh': '主页',
      'hi': 'होम',
      'es': 'Inicio',
      'ar': 'الرئيسية',
      'fr': 'Accueil',
      'bn': 'হোম',
      'pt': 'Início',
      'id': 'Beranda',
      'ur': 'ہوم',
      'mr': 'होम',
      'te': 'హోమ్',
      'ta': 'முகப்பு',
      'gu': 'હોમ',
      'kn': 'ಮುಖಪುಟ',
      'or': 'ହୋମ୍',
      'ml': 'ഹോം',
    },
    'Growth': {
      'en': 'Growth',
      'zh': '成长',
      'hi': 'प्रगति',
      'es': 'Progreso',
      'ar': 'التقدم',
      'fr': 'Progrès',
      'bn': 'অগ্রগতি',
      'pt': 'Progresso',
      'id': 'Kemajuan',
      'ur': 'ترقی',
      'mr': 'प्रगती',
      'te': 'పురోగతి',
      'ta': 'வளர்ச்சி',
      'gu': 'પ્રગતિ',
      'kn': 'ಪ್ರಗತಿ',
      'or': 'ପ୍ରଗତି',
      'ml': 'പുരോഗതി',
    },
    'Friends': {
      'en': 'Friends',
      'zh': '好友',
      'hi': 'मित्र',
      'es': 'Amigos',
      'ar': 'الأصدقاء',
      'fr': 'Amis',
      'bn': 'বন্ধু',
      'pt': 'Amigos',
      'id': 'Teman',
      'ur': 'دوست',
      'mr': 'मित्र',
      'te': 'మిత్రులు',
      'ta': 'நண்பர்கள்',
      'gu': 'મિત્રો',
      'kn': 'ಸ್ನೇಹಿತರು',
      'or': 'ବନ୍ଧୁ',
      'ml': 'സുഹൃത്തുക്കൾ',
    },
    'Me': {
      'en': 'Me',
      'zh': '我',
      'hi': 'मैं',
      'es': 'Perfil',
      'ar': 'أنا',
      'fr': 'Profil',
      'bn': 'আমি',
      'pt': 'Perfil',
      'id': 'Saya',
      'ur': 'میں',
      'mr': 'मी',
      'te': 'నేను',
      'ta': 'நான்',
      'gu': 'હું',
      'kn': 'ನಾನು',
      'or': 'ମୁଁ',
      'ml': 'ഞാൻ',
    },
    'GET STARTED': {
      'en': 'GET STARTED',
      'zh': '开始体验',
      'hi': 'शुरू करें',
      'es': 'EMPEZAR',
      'ar': 'ابدأ الآن',
      'fr': 'COMMENCER',
      'bn': 'শুরু করুন',
      'pt': 'COMEÇAR',
      'id': 'MULAI',
      'ur': 'شروع کریں',
      'mr': 'सुरू करा',
      'te': 'ప్రారంభించండి',
      'ta': 'தொடங்கவும்',
      'gu': 'શરૂ કરો',
      'kn': 'ಪ್ರಾರಂಭಿಸಿ',
      'or': 'ଆରମ୍ଭ କରନ୍ତୁ',
      'ml': 'ആരംഭിക്കുക',
    },
    'I ALREADY HAVE AN ACCOUNT': {
      'en': 'I ALREADY HAVE AN ACCOUNT',
      'zh': '我已有账号',
      'hi': 'मेरा पहले से खाता है',
      'es': 'YA TENGO CUENTA',
      'ar': 'لدي حساب بالفعل',
      'fr': 'J\'AI DÉJÀ UN COMPTE',
      'bn': 'আমার আগে থেকেই অ্যাকাউন্ট আছে',
      'pt': 'JÁ TENHO CONTA',
      'id': 'SAYA SUDAH PUNYA AKUN',
      'ur': 'میرا پہلے سے اکاؤنٹ ہے',
      'mr': 'माझे आधीपासून खाते आहे',
      'te': 'నాకు ఇప్పటికే ఖాతా ఉంది',
      'ta': 'எனக்கு ஏற்கனவே கணக்கு உள்ளது',
      'gu': 'મારું પહેલેથી ખાતું છે',
      'kn': 'ನನ್ನ ಬಳಿ ಈಗಾಗಲೇ ಖಾತೆ ಇದೆ',
      'or': 'ମୋର ପୂର୍ବରୁ ଆକାଉଣ୍ଟ୍ ଅଛି',
      'ml': 'എനിക്ക് ഇതിനകം അക്കൗണ്ട് ഉണ്ട്',
    },
    'CONTINUE': {
      'en': 'CONTINUE',
      'zh': '继续',
      'hi': 'आगे बढ़ें',
      'es': 'CONTINUAR',
      'ar': 'متابعة',
      'fr': 'CONTINUER',
      'bn': 'চালিয়ে যান',
      'pt': 'CONTINUAR',
      'id': 'LANJUTKAN',
      'ur': 'جاری رکھیں',
      'mr': 'पुढे जा',
      'te': 'కొనసాగించండి',
      'ta': 'தொடரவும்',
      'gu': 'આગળ વધો',
      'kn': 'ಮುಂದುವರಿಸಿ',
      'or': 'ଆଗକୁ ବଢ଼ନ୍ତୁ',
      'ml': 'തുടരുക',
    },
    'CHECK': {
      'en': 'CHECK',
      'zh': '检查',
      'hi': 'जाँचें',
      'es': 'COMPROBAR',
      'ar': 'تحقق',
      'fr': 'VÉRIFIER',
      'bn': 'যাচাই করুন',
      'pt': 'VERIFICAR',
      'id': 'PERIKSA',
      'ur': 'چیک کریں',
      'mr': 'तपासा',
      'te': 'తనిఖీ చేయండి',
      'ta': 'சரிபார்',
      'gu': 'તપાસો',
      'kn': 'ಪರಿಶೀಲಿಸಿ',
      'or': 'ଯାଞ୍ଚ କରନ୍ତୁ',
      'ml': 'പരിശോധിക്കുക',
    },
    'NOT NOW': {
      'en': 'NOT NOW',
      'zh': '暂不',
      'hi': 'अभी नहीं',
      'es': 'AHORA NO',
      'ar': 'ليس الآن',
      'fr': 'PAS MAINTENANT',
      'bn': 'এখন নয়',
      'pt': 'AGORA NÃO',
      'id': 'NANTI SAJA',
      'ur': 'ابھی نہیں',
      'mr': 'आत्ता नाही',
      'te': 'ఇప్పుడు కాదు',
      'ta': 'இப்போது இல்லை',
      'gu': 'અત્યારે નહીં',
      'kn': 'ಈಗ ಬೇಡ',
      'or': 'ଏବେ ନୁହେଁ',
      'ml': 'ഇപ്പോൾ വേണ്ട',
    },
    'SET REMINDER': {
      'en': 'SET REMINDER',
      'zh': '设置提醒',
      'hi': 'रिमाइंडर सेट करें',
      'es': 'ACTIVAR AVISO',
      'ar': 'ضبط التذكير',
      'fr': 'ACTIVER LE RAPPEL',
      'bn': 'রিমাইন্ডার সেট করুন',
      'pt': 'DEFINIR LEMBRETE',
      'id': 'ATUR PENGINGAT',
      'ur': 'یاد دہانی سیٹ کریں',
      'mr': 'रिमाइंडर सेट करा',
      'te': 'రిమైండర్ సెట్ చేయండి',
      'ta': 'நினைவூட்டல் அமை',
      'gu': 'રિમાઇન્ડર સેટ કરો',
      'kn': 'ಜ್ಞಾಪನೆ ಹೊಂದಿಸಿ',
      'or': 'ରିମାଇଣ୍ଡର୍ ସେଟ୍ କରନ୍ତୁ',
      'ml': 'റിമൈൻഡർ സജ്ജമാക്കുക',
    },
    'TRY A SIMILAR ONE': {
      'en': 'TRY A SIMILAR ONE',
      'zh': '试试类似题',
      'hi': 'मिलता-जुलता प्रयास करें',
      'es': 'INTENTAR UNO SIMILAR',
      'ar': 'جرّب سؤالاً مشابهاً',
      'fr': 'ESSAYER UN SIMILAIRE',
      'bn': 'অনুরূপ একটি চেষ্টা করুন',
      'pt': 'TENTAR UM PARECIDO',
      'id': 'COBA YANG SERUPA',
      'ur': 'ملتا جلتا سوال آزمائیں',
      'mr': 'तसाच प्रयत्न करा',
      'te': 'ఇలాంటి మరొకటి ప్రయత్నించండి',
      'ta': 'இதே போன்ற ஒன்றை முயற்சிக்கவும்',
      'gu': 'આવો જ બીજો પ્રશ્ન',
      'kn': 'ಇದೇ ರೀತಿಯ ಇನ್ನೊಂದು ಪ್ರಯತ್ನಿಸಿ',
      'or': 'ଏହିପରି ଆଉ ଏକ ଚେଷ୍ଟା କରନ୍ତୁ',
      'ml': 'സമാനമായ ഒന്ന് ശ്രമിക്കുക',
    },
    'TRY A HARDER ROUND': {
      'en': 'TRY A HARDER ROUND',
      'zh': '挑战更难一关',
      'hi': 'कठिन राउंड आज़माएँ',
      'es': 'RONDA MÁS DIFÍCIL',
      'ar': 'جرّب جولة أصعب',
      'fr': 'NIVEAU PLUS DIFFICILE',
      'bn': 'আরও কঠিন রাউন্ড খেলুন',
      'pt': 'TENTAR RODADA DIFÍCIL',
      'id': 'COBA BABAK LEBIH SULIT',
      'ur': 'مشکل راؤنڈ آزمائیں',
      'mr': 'कठीण फेरी खेळा',
      'te': 'మరింత కష్టమైన రౌండ్',
      'ta': 'கடினமான சுற்றை முயற்சிக்கவும்',
      'gu': 'વધુ મુશ્કેલ રાઉન્ડ',
      'kn': 'ಕಠಿಣ ಸುತ್ತು ಪ್ರಯತ್ನಿಸಿ',
      'or': 'କଠିନ ରାଉଣ୍ଡ ଚେଷ୍ଟା କରନ୍ତୁ',
      'ml': 'കടുപ്പമേറിയ റൗണ്ട് ശ്രമിക്കുക',
    },
    'DONE FOR TODAY': {
      'en': 'DONE FOR TODAY',
      'zh': '今日完成',
      'hi': 'आज के लिए पूरा',
      'es': 'LISTO POR HOY',
      'ar': 'انتهيت لليوم',
      'fr': 'TERMINÉ POUR AUJOURD\'HUI',
      'bn': 'আজকের জন্য শেষ',
      'pt': 'CONCLUÍDO POR HOJE',
      'id': 'SELESAI HARI INI',
      'ur': 'آج کے لیے مکمل',
      'mr': 'आजसाठी पूर्ण',
      'te': 'ఈ రోజుకు పూర్తయింది',
      'ta': 'இன்று முடிந்தது',
      'gu': 'આજ માટે પૂર્ણ',
      'kn': 'ಇಂದಿಗೆ ಪೂರ್ಣಗೊಂಡಿದೆ',
      'or': 'ଆଜି ପାଇଁ ସମ୍ପୂର୍ଣ୍ଣ',
      'ml': 'ഇന്നത്തേക്ക് പൂർത്തിയായി',
    },
    'Read aloud': {
      'en': 'Read aloud',
      'zh': '朗读题目',
      'hi': 'पढ़कर सुनाएँ',
      'es': 'Leer en voz alta',
      'ar': 'اقرأ بصوت عالٍ',
      'fr': 'Lire à voix haute',
      'bn': 'পড়ে শোনান',
      'pt': 'Ler em voz alta',
      'id': 'Bacakan',
      'ur': 'بلند آواز سے پڑھیں',
      'mr': 'मोठ्याने वाचा',
      'te': 'బిగ్గరగా చదవండి',
      'ta': 'சத்தமாகப் படிக்கவும்',
      'gu': 'વાંચી સંભળાવો',
      'kn': 'ಗಟ್ಟಿಯಾಗಿ ಓದಿ',
      'or': 'ଜୋରରେ ପଢ଼ନ୍ତୁ',
      'ml': 'ഉറക്കെ വായിക്കുക',
    },
    'Skip for now': {
      'en': 'Skip for now',
      'zh': '先跳过',
      'hi': 'अभी छोड़ें',
      'es': 'Saltar por ahora',
      'ar': 'تخطي الآن',
      'fr': 'Passer',
      'bn': 'এখন এড়িয়ে যান',
      'pt': 'Pular por agora',
      'id': 'Lewati dulu',
      'ur': 'ابھی چھوڑیں',
      'mr': 'आत्ता वगळा',
      'te': 'ఇప్పుడు దాటవేయండి',
      'ta': 'இப்போது தவிர்',
      'gu': 'હાલ છોડો',
      'kn': 'ಈಗ ಬಿಟ್ಟುಬಿಡಿ',
      'or': 'ବର୍ତ୍ତମାନ ଛାଡ଼ନ୍ତୁ',
      'ml': 'ഇപ്പോൾ ഒഴിവാക്കുക',
    },
    'Report this question': {
      'en': 'Report this question',
      'zh': '反馈此题',
      'hi': 'प्रश्न की रिपोर्ट करें',
      'es': 'Reportar pregunta',
      'ar': 'أبلغ عن هذا السؤال',
      'fr': 'Signaler',
      'bn': 'প্রশ্নটি রিপোর্ট করুন',
      'pt': 'Reportar questão',
      'id': 'Laporkan soal',
      'ur': 'سوال کی رپورٹ کریں',
      'mr': 'प्रश्नाची तक्रार करा',
      'te': 'ప్రశ్నను నివేదించండి',
      'ta': 'கேள்வியைப் புகாரளி',
      'gu': 'પ્રશ્નની જાણ કરો',
      'kn': 'ಪ್ರಶ್ನೆಯನ್ನು ವರದಿ ಮಾಡಿ',
      'or': 'ପ୍ରଶ୍ନ ରିପୋର୍ଟ କରନ୍ତୁ',
      'ml': 'ചോദ്യം റിപ്പോർട്ട് ചെയ്യുക',
    },
    'Ask a Question': {
      'en': 'Ask a Question',
      'zh': '提问求助',
      'hi': 'सवाल पूछें',
      'es': 'Hacer una pregunta',
      'ar': 'اطرح سؤالاً',
      'fr': 'Poser une question',
      'bn': 'প্রশ্ন করুন',
      'pt': 'Fazer uma pergunta',
      'id': 'Ajukan Pertanyaan',
      'ur': 'سوال پوچھیں',
      'mr': 'प्रश्न विचारा',
      'te': 'ప్రశ్న అడగండి',
      'ta': 'கேள்வி கேளுங்கள்',
      'gu': 'પ્રશ્ન પૂછો',
      'kn': 'ಪ್ರಶ್ನೆ ಕೇಳಿ',
      'or': 'ପ୍ରଶ୍ନ ପଚାରନ୍ତୁ',
      'ml': 'ചോദ്യം ചോദിക്കുക',
    },
    'Choose your language': {
      'en': 'Choose your language',
      'zh': '选择您的语言',
      'hi': 'अपनी भाषा चुनें',
      'es': 'Elige tu idioma',
      'ar': 'اختر لغتك',
      'fr': 'Choisissez votre langue',
      'bn': 'আপনার ভাষা বেছে নিন',
      'pt': 'Escolha seu idioma',
      'id': 'Pilih bahasa Anda',
      'ur': 'اپنی زبان منتخب کریں',
      'mr': 'तुमची भाषा निवडा',
      'te': 'మీ భాషను ఎంచుకోండి',
      'ta': 'உங்கள் மொழியைத் தேர்ந்தெடுக்கவும்',
      'gu': 'તમારી ભાષા પસંદ કરો',
      'kn': 'ನಿಮ್ಮ ಭಾಷೆಯನ್ನು ಆಯ್ಕೆಮಾಡಿ',
      'or': 'ଆପଣଙ୍କ ଭାଷା ବାଛନ୍ତୁ',
      'ml': 'നിങ്ങളുടെ ഭാഷ തിരഞ്ഞെടുക്കുക',
    },
    'Who is playing today?': {
      'en': 'Who is playing today?',
      'zh': '今天是谁来训练？',
      'hi': 'आज कौन खेल रहा है?',
      'es': '¿Quién juega hoy?',
      'ar': 'من يتدرب اليوم؟',
      'fr': 'Qui joue aujourd’hui ?',
      'bn': 'আজ কে খেলছে?',
      'pt': 'Quem está jogando hoje?',
      'id': 'Siapa yang bermain hari ini?',
      'ur': 'آج کون کھیل رہا ہے؟',
      'mr': 'आज कोण खेळत आहे?',
      'te': 'ఈరోజు ఎవరు ఆడుతున్నారు?',
      'ta': 'இன்று யார் விளையாடுகிறார்கள்?',
      'gu': 'આજે કોણ રમી રહ્યું છે?',
      'kn': 'ಇಂದು ಯಾರು ಆಡುತ್ತಿದ್ದಾರೆ?',
      'or': 'ଆଜି କିଏ ଖେଳୁଛି?',
      'ml': 'ഇന്ന് ആരാണ് കളിക്കുന്നത്?',
    },
    'Practice daily puzzles. Track your cognitive progress.': {
      'en': 'Practice daily puzzles. Track your cognitive progress.',
      'zh': '每天练习谜题，追踪你的认知进步。',
      'hi': 'रोज़ पहेलियाँ अभ्यास करें। अपनी संज्ञानात्मक प्रगति देखें।',
      'es': 'Practica retos diarios y sigue tu progreso cognitivo.',
      'ar': 'تدرّب على ألغاز يومية وتابع تقدّمك الإدراكي.',
      'fr': 'Pratiquez chaque jour et suivez vos progrès.',
      'bn': 'প্রতিদিন ধাঁধা অনুশীলন করুন এবং আপনার অগ্রগতি দেখুন।',
      'pt': 'Pratique desafios diários e acompanhe seu progresso.',
      'id': 'Latih teka-teki harian dan pantau kemajuan Anda.',
      'ur': 'روزانہ پہیلیاں مشق کریں اور اپنی پیش رفت دیکھیں۔',
      'mr': 'दररोज कोडी सोडवा आणि तुमची प्रगती पहा.',
      'te': 'రోజూ పజిల్స్ సాధన చేసి మీ పురోగతిని చూడండి.',
      'ta': 'தினமும் புதிர்கள் பயிற்சி செய்து உங்கள் முன்னேற்றத்தை அறியுங்கள்.',
      'gu': 'રોજ કોયડા પ્રેક્ટિસ કરો અને તમારી પ્રગતિ જુઓ.',
      'kn': 'ಪ್ರತಿದಿನ ಒಗಟುಗಳನ್ನು ಅಭ್ಯಾಸ ಮಾಡಿ ಮತ್ತು ನಿಮ್ಮ ಪ್ರಗತಿ ನೋಡಿ.',
      'or': 'ପ୍ରତିଦିନ ପଜଲ୍ ଅଭ୍ୟାସ କରନ୍ତୁ ଏବଂ ଆପଣଙ୍କ ଅଗ୍ରଗତି ଦେଖନ୍ତୁ।',
      'ml': 'ദിനവും പസിലുകൾ പരിശീലിച്ച് നിങ്ങളുടെ പുരോഗതി കാണൂ.',
    },
    'Level Up Daily!': {
      'en': 'Level Up Daily!',
      'zh': '每日升级！',
      'hi': 'रोज़ आगे बढ़ें!',
      'es': '¡Sube de nivel!',
      'ar': 'ارتقِ يوميًا!',
      'fr': 'Progressez chaque jour !',
      'bn': 'প্রতিদিন এগিয়ে যান!',
      'pt': 'Evolua todo dia!',
      'id': 'Naik Level Harian!',
      'ur': 'روزانہ آگے بڑھیں!',
      'mr': 'दररोज प्रगती करा!',
      'te': 'ప్రతిరోజూ ఎదగండి!',
      'ta': 'தினமும் உயருங்கள்!',
      'gu': 'રોજ આગળ વધો!',
      'kn': 'ಪ್ರತಿದಿನ ಮೇಲೇರಿ!',
      'or': 'ପ୍ରତିଦିନ ଆଗକୁ ବଢ଼ନ୍ତୁ!',
      'ml': 'ദിനവും മുന്നേറൂ!',
    },
    'Friends & Goals': {
      'en': 'Friends & Goals',
      'zh': '好友与目标',
      'hi': 'मित्र और लक्ष्य',
      'es': 'Amigos y Metas',
      'ar': 'الأصدقاء والأهداف',
      'fr': 'Amis et Objectifs',
      'bn': 'বন্ধু ও লক্ষ্য',
      'pt': 'Amigos e Metas',
      'id': 'Teman & Target',
      'ur': 'دوست اور اہداف',
      'mr': 'मित्र आणि ध्येये',
      'te': 'స్నేహితులు & లక్ష్యాలు',
      'ta': 'நண்பர்கள் & இலக்குகள்',
      'gu': 'મિત્રો અને લક્ષ્યો',
      'kn': 'ಸ್ನೇಹಿತರು ಮತ್ತು ಗುರಿಗಳು',
      'or': 'ବନ୍ଧୁ ଓ ଲକ୍ଷ୍ୟ',
      'ml': 'സുഹൃത്തുക്കളും ലക്ഷ്യങ്ങളും',
    },
    'Theme Preview': {
      'en': 'Theme Preview',
      'zh': '主题抢先预览',
      'hi': 'थीम प्रीव्यू',
      'es': 'Vista previa del tema',
      'ar': 'معاينة الثيم',
      'fr': 'Aperçu du thème',
      'bn': 'থিম প্রিভিউ',
      'pt': 'Prévia do tema',
      'id': 'Pratinjau Tema',
      'ur': 'تھیم پیش نظارہ',
      'mr': 'थीम पूर्वावलोकन',
      'te': 'థీమ్ ప్రివ్యూ',
      'ta': 'தீம் முன்னோட்டம்',
      'gu': 'થીમ પ્રીવ્યૂ',
      'kn': 'ಥೀಮ್ ಮುನ್ನೋಟ',
      'or': 'ଥିମ୍ ପ୍ରିଭ୍ୟୁ',
      'ml': 'തീം പ്രിവ്യൂ',
    },
    'Pin Streak Widget': {
      'en': 'Pin Streak Widget',
      'zh': '固定连胜小组件',
      'hi': 'स्ट्रीक विजेट पिन करें',
      'es': 'Fijar widget de racha',
      'ar': 'تثبيت ودجت السلسلة',
      'fr': 'Épingler le widget série',
      'bn': 'স্ট্রিক উইজেট পিন করুন',
      'pt': 'Fixar widget de sequência',
      'id': 'Sematkan Widget Streak',
      'ur': 'اسٹریک وجیٹ پن کریں',
      'mr': 'स्ट्रीक विजेट पिन करा',
      'te': 'స్ట్రీక్ విడ్జెట్ పిన్ చేయండి',
      'ta': 'ஸ்ட்ரீக் விட்ஜெட்டைப் பொருத்து',
      'gu': 'સ્ટ્રીક વિજેટ પિન કરો',
      'kn': 'ಸ್ಟ್ರೀಕ್ ವಿಜೆಟ್ ಪಿನ್ ಮಾಡಿ',
      'or': 'ଷ୍ଟ୍ରିକ୍ ୱିଜେଟ୍ ପିନ୍ କରନ୍ତୁ',
      'ml': 'സ്ട്രീക്ക് വിഡ്ജറ്റ് പിൻ ചെയ്യുക',
    },
  };

  static bool isRtl(String code) => code == 'ar' || code == 'ur';

  /// Engaging variable push-notification headlines (localized + rotating streak moods).
  static List<Map<String, String>> engagingNotifications(String lang, int streak, int unit) {
    return switch (lang) {
      'hi' => [
          {'title': '🔥 $streak दिन की स्ट्रीक चमक रही है!', 'body': 'सिर्फ 2 मिनट की पहेली आपका दिमाग तेज़ रखती है। यूनिट $unit इंतज़ार कर रही है!'},
          {'title': '🧠 Nova आपके अगले कदम का इंतज़ार कर रही है', 'body': 'क्या आप आज यूनिट $unit की चुनौतियाँ जीत सकते हैं?'},
          {'title': '⚡ 60-सेकंड ब्रेन बूस्ट तैयार!', 'body': 'अभी खेलें और अगली थीम अनलॉक करने के करीब पहुँचें।'},
        ],
      'gu' => [
          {'title': '🔥 $streak દિવસની સ્ટ્રીક ચમકે છે!', 'body': 'ફક્ત 2 મિનિટની પઝલ તમારું મગજ તેજ રાખે છે. યુનિટ $unit તૈયાર છે!'},
          {'title': '🧠 Nova તમારી રાહ જુએ છે!', 'body': 'આજે યુનિટ $unit ની ચેલેન્જ જીતવા તૈયાર છો?'},
          {'title': '⚡ 60-સેકન્ડ બ્રેઈન બૂસ્ટ તૈયાર!', 'body': 'હમણાં જ રમો અને નવી થીમ અનલોક કરો!'},
        ],
      'es' => [
          {'title': '🔥 ¡Tu racha de $streak días brilla!', 'body': 'Un reto de 2 minutos mantiene tu mente ágil en la Unidad $unit.'},
          {'title': '🧠 Nova guardó un acertijo para ti', 'body': 'Completa la Unidad $unit para desbloquear la siguiente escena.'},
          {'title': '⚡ ¡Impulso mental de 60 segundos!', 'body': 'No dejes enfriar la chispa: gana XP extra hoy.'},
        ],
      'ar' => [
          {'title': '🔥 سلسلتك الممتدة لـ $streak يومًا تتألق!', 'body': 'لغز لمدة دقيقتين يبقي عقلك حادًا في الوحدة $unit.'},
          {'title': '🧠 نوفا جهزت لك تحديًا جديدًا', 'body': 'أكمل الوحدة $unit لفتح المشهد التالي.'},
          {'title': '⚡ دفعة ذكاء في 60 ثانية!', 'body': 'حافظ على نشاطك واكسب نقاط خبرة اليوم.'},
        ],
      'fr' => [
          {'title': '🔥 Série de $streak jours en feu !', 'body': 'Un défi de 2 minutes garde votre esprit vif dans l’Unité $unit.'},
          {'title': '🧠 Nova vous a réservé une énigme', 'body': 'Terminez l’Unité $unit pour débloquer le thème suivant.'},
          {'title': '⚡ Boost cérébral de 60 secondes !', 'body': 'Gardez le rythme et gagnez des XP bonus aujourd’hui.'},
        ],
      _ => [
          {'title': '🔥 Keep that $streak-day streak alive!', 'body': 'Just 2 minutes in Unit $unit keeps your neural spark firing.'},
          {'title': '🧠 Nova spotted a clever pattern for you!', 'body': 'Clear Unit $unit puzzles to unlock the next evolving theme.'},
          {'title': '⚡ 60-Second Brain Boost Ready!', 'body': 'Jump into a quick puzzle now before your streak cools down.'},
          {'title': '🚀 Almost ready to unlock the next stage!', 'body': 'One sharp round brings you closer to the next chapter theme.'},
        ],
    };
  }

  static String tr(String lang, String key) {
    final map = _phrases[key] ?? appPhrasesExtra[key];
    if (map == null) return key;
    return map[lang] ?? map['en'] ?? key;
  }

  static String t(String lang, String en, String hi,
      [String? gu, String? es, String? fr]) {
    final dict = _phrases[en] ?? appPhrasesExtra[en];
    if (dict != null && dict.containsKey(lang)) {
      return dict[lang]!;
    }
    return switch (lang) {
      'hi' => hi,
      'gu' => gu ?? en,
      'es' => es ?? en,
      'fr' => fr ?? en,
      _ => en,
    };
  }

  /// Localized full application overview shown when selecting a language.
  static String appOverview(String lang) => switch (lang) {
        'zh' =>
          '10个主题章节（丛林、学校、学院、医院、现代与太空）• 每章10单元×10任务×10题 • 5颗心（答错-1，每5小时及完成5关+1）• 每24小时最多3次测试 • 男子/女子卡通头像与照片生成',
        'hi' =>
          '10 थीम अध्याय (जंगल, स्कूल, कॉलेज, अस्पताल, आधुनिक व अंतरिक्ष) • हर अध्याय 10 यूनिट × 10 टास्क × 10 प्रश्न • 5 हार्ट्स (गलती पर -1, हर 5 घंटे व 5 टास्क पूरे करने पर +1) • 24 घंटे में अधिकतम 3 टेस्ट • पुरुष/महिला कार्टून व फ़ोटो अवतार',
        'es' =>
          '10 capítulos temáticos (Selva, Escuela, Universidad, Hospital, Era Moderna y Espacio) • 10 unidades × 10 tareas × 10 preguntas • 5 corazones (-1 fallo, +1 cada 5h y cada 5 retos) • Máx. 3 pruebas / 24h • Avatar caricatura de foto',
        'ar' =>
          '10 فصول بمشاهد حية (الغابة، المدرسة، الكلية، المستشفى، العصر الحديث والفضاء) • 10 وحدات × 10 مهام × 10 أسئلة • 5 قلوب (-1 عند الخطأ، +1 كل 5 ساعات و5 مهام) • 3 اختبارات كل 24 ساعة • أفاتار كرتوني من صورتك',
        'fr' =>
          '10 chapitres thématiques (Jungle, École, Université, Hôpital, Ère moderne & Espace) • 10 unités × 10 défis × 10 questions • 5 cœurs (-1 erreur, +1 / 5h & 5 réussites) • Max 3 tests / 24h • Avatar cartoon depuis photo',
        'bn' =>
          '১০টি থিম অধ্যায় (জঙ্গল, স্কুল, কলেজ, হাসপাতাল, আধুনিক যুগ ও মহাকাশ) • ১০ ইউনিট × ১০ টাস্ক × ১০ প্রশ্ন • ৫টি হার্ট (ভুলে -১, প্রতি ৫ ঘণ্টা ও ৫ জয়ে +১) • ২৪ ঘণ্টায় সর্বোচ্চ ৩টি টেস্ট • ছবি থেকে কার্টুন অবতার',
        'pt' =>
          '10 capítulos temáticos (Selva, Escola, Faculdade, Hospital, Era Moderna e Espaço) • 10 unidades × 10 tarefas × 10 questões • 5 corações (-1 erro, +1 a cada 5h e 5 vitórias) • Máx. 3 testes / 24h • Avatar cartoon por foto',
        'id' =>
          '10 bab bertema (Hutan, Sekolah, Kampus, Rumah Sakit, Era Modern & Luar Angkasa) • 10 unit × 10 tugas × 10 soal • 5 hati (-1 salah, +1 tiap 5 jam & 5 tugas) • Maks. 3 tes / 24 jam • Avatar kartun pria/wanita dari foto',
        'ur' =>
          '10 تھیم ابواب (جنگل، اسکول، کالج، اسپتال، جدید دور اور خلا) • 10 یونٹس × 10 ٹاسک × 10 سوالات • 5 دل (غلطی پر -1، ہر 5 گھنٹے اور 5 مکمل ٹاسک پر +1) • 24 گھنٹوں میں زیادہ سے زیادہ 3 ٹیسٹ • تصویر سے کارٹون اوتار',
        'mr' =>
          '10 थीम प्रकरणे (जंगल, शाळा, कॉलेज, हॉस्पिटल, आधुनिक युग व अंतराळ) • 10 युनिट्स × 10 टास्क × 10 प्रश्न • 5 हार्ट्स (चुकीवर -1, दर 5 तासांनी व 5 पूर्ण केल्यावर +1) • 24 तासांत कमाल 3 चाचण्या • फोटोवरून कार्टून अवतार',
        'te' =>
          '10 థీమ్ అధ్యాయాలు (అడవి, పాఠశాల, కళాశాల, ఆసుపత్రి, ఆధునిక యుగం & అంతరిక్షం) • 10 యూనిట్లు × 10 టాస్క్‌లు × 10 ప్రశ్నలు • 5 హార్ట్‌లు (తప్పుకు -1, ప్రతి 5 గం. & 5 టాస్క్‌లకు +1) • 24 గం.లో గరిష్టంగా 3 పరీక్షలు',
        'ta' =>
          '10 கருப்பொருள் அத்தியாயங்கள் (காடு, பள்ளி, கல்லூரி, மருத்துவமனை, நவீன காலம் & விண்வெளி) • 10 அலகுகள் × 10 பணிகள் × 10 கேள்விகள் • 5 இதயங்கள் (தவறுக்கு -1, 5 மணி மற்றும் 5 பணிகளுக்கு +1) • 24 மணி நேரத்தில் 3 தேர்வுகள் மட்டும்',
        'gu' =>
          '10 થીમ પ્રકરણો (જંગલ, શાળા, કોલેજ, હોસ્પિટલ, આધુનિક યુગ અને અવકાશ) • 10 યુનિટ × 10 ટાસ્ક × 10 પ્રશ્નો • 5 હાર્ટ (ભૂલ પર -1, દર 5 કલાકે અને 5 પૂર્ણ ટાસ્ક પર +1) • 24 કલાકમાં વધુમાં વધુ 3 ટેસ્ટ • ફોટો કાર્ટૂન અવતાર',
        'kn' =>
          '10 ವಿಷಯ ಅಧ್ಯಾಯಗಳು (ಕಾಡು, ಶಾಲೆ, ಕಾಲೇಜು, ಆಸ್ಪತ್ರೆ, ಆಧುನಿಕ ಯುಗ ಮತ್ತು ಬಾಹ್ಯಾಕಾಶ) • 10 ಘಟಕಗಳು × 10 ಕಾರ್ಯಗಳು × 10 ಪ್ರಶ್ನೆಗಳು • 5 ಹೃದಯಗಳು (ತಪ್ಪಿಗೆ -1, ಪ್ರತಿ 5 ಗಂಟೆ & 5 ಪೂರ್ಣತೆಗೆ +1) • 24 ಗಂಟೆಯಲ್ಲಿ ಗರಿಷ್ಠ 3 ಪರೀಕ್ಷೆಗಳು',
        'or' =>
          '10 ଥିମ୍ ଅଧ୍ୟାୟ (ଜଙ୍ଗଲ, ବିଦ୍ୟାଳୟ, କଲେଜ, ଡାକ୍ତରଖାନା, ଆଧୁନିକ ଯୁଗ ଓ ମହାକାଶ) • 10 ୟୁନିଟ୍ × 10 ଟାସ୍କ × 10 ପ୍ରଶ୍ନ • 5 ହାର୍ଟ (ଭୁଲରେ -1, ପ୍ରତି 5 ଘଣ୍ଟା ଓ 5 ସଫଳତାରେ +1) • 24 ଘଣ୍ଟାରେ ସର୍ବାধিক 3 ପରୀକ୍ଷା',
        'ml' =>
          '10 തീം അധ്യായങ്ങൾ (കാട്, സ്കൂൾ, കോളേജ്, ആശുപത്രി, ആധുനിക യുഗം & ബഹിരാകാശം) • 10 യൂണിറ്റുകൾ × 10 ടാസ്ക്കുകൾ × 10 ചോദ്യങ്ങൾ • 5 ഹൃദയങ്ങൾ (തെറ്റിന് -1, 5 മണിക്കൂറിലും 5 വിജയത്തിലും +1) • 24 മണിക്കൂറിൽ പരമാവധി 3 ടെസ്റ്റുകൾ',
        _ =>
          '10 themed chapters (Jungle, School, College, Hospital, Modern & Cosmic) • 10 units × 10 tasks × 10 questions • 5 hearts (-1 on mistake, +1 every 5h & 5 wins) • Max 3 tests / 24h • Male/Female photo-to-cartoon avatars & competitions.',
      };

  // Navigation (4 tabs)
  static String navHome(String l) => tr(l, 'Home');
  static String navGrowth(String l) => tr(l, 'Growth');
  static String navFriends(String l) => tr(l, 'Friends');
  static String navMe(String l) => tr(l, 'Me');

  // Welcome & Onboarding
  static String getStarted(String l) => tr(l, 'GET STARTED');
  static String haveAccount(String l) => tr(l, 'I ALREADY HAVE AN ACCOUNT');
  static String continueBtn(String l) => tr(l, 'CONTINUE');
  static String notNow(String l) => tr(l, 'NOT NOW');
  static String setReminder(String l) => tr(l, 'SET REMINDER');

  // Session & Actions
  static String checkBtn(String l) => tr(l, 'CHECK');
  static String trySimilar(String l) => tr(l, 'TRY A SIMILAR ONE');
  static String tryHarder(String l) => tr(l, 'TRY A HARDER ROUND');
  static String doneToday(String l) => tr(l, 'DONE FOR TODAY');
  static String readAloud(String l) => tr(l, 'Read aloud');
  static String skipForNow(String l) => tr(l, 'Skip for now');
  static String reportQuestion(String l) => tr(l, 'Report this question');
  static String askQuestion(String l) => tr(l, 'Ask a Question');
  static String themeLight(String l) =>
      t(l, 'White Mode', 'लाइट मोड', 'લાઇટ મોડ', 'Modo claro', 'Mode clair');
  static String themeDark(String l) =>
      t(l, 'Dark Mode', 'डार्क मोड', 'ડાર્ક મોડ', 'Modo oscuro', 'Mode sombre');

  static List<String> wrongAnswerLines(String l) => switch (l) {
        'hi' => const [
            'इस बार नहीं — 1 हार्ट कम हुआ। यहाँ इसकी तरकीब देखें।',
            'हर चूक दिमाग़ को सिखाती है कि आगे क्या सीखना है।',
            'अच्छा प्रयास! आइए देखें यह कैसे हल होता है।',
          ],
        'gu' => const [
            'આ વખતે નહીં — 1 હાર્ટ ઓછું થયું. અહીં રીત જુઓ.',
            'દરેક ભૂલ મગજને આગળ શું શીખવું તે બતાવે છે.',
            'સારો પ્રયાસ! ચાલો જોઈએ આ કેવી રીતે ઉકેલાય.',
          ],
        'es' => const [
            'Esta vez no (-1 corazón). Aquí tienes el truco.',
            'Cada fallo enseña a tu mente qué practicar después.',
            'Buen intento. Veamos cómo funciona.',
          ],
        'fr' => const [
            'Pas cette fois (-1 cœur). Voici l’astuce.',
            'Chaque erreur montre quoi travailler ensuite.',
            'Bel essai ! Voyons comment résoudre cela.',
          ],
        'zh' => const [
            '这次没答对（-1 颗心）。来看看解题技巧。',
            '每一次思考都在锻炼大脑，我们再看一遍步骤。',
          ],
        'ar' => const [
            'ليست هذه المرة (-1 قلب). إليك طريقة الحل.',
            'كل محاولة تدرب عقلك على التفكير الأسرع.',
          ],
        _ => const [
            "Not this time (-1 heart). Here's the trick.",
            'Every miss shows your brain what to learn next.',
            "Good try. Let's see how this one works.",
          ],
      };

  static List<String> closeSessionLines(String l) => switch (l) {
        'hi' => const [
            'बहुत करीब! आप कौशल मज़बूत कर रहे हैं।',
            'आप सोच से ज़्यादा करीब हैं। एक और राउंड आज़माएँ।',
          ],
        'gu' => const [
            'ખૂબ નજીક! તમે કૌશલ્ય મજબૂત બનાવી રહ્યા છો.',
            'તમે ધાર્યા કરતાં વધુ નજીક છો. વધુ એક રાઉન્ડ રમો.',
          ],
        'es' => const [
            '¡Muy cerca! Estás construyendo tu habilidad.',
            'Estás más cerca de lo que crees. Intenta otra ronda.',
          ],
        'fr' => const [
            'Tout près ! Vous renforcez votre compétence.',
            'Plus proche que vous ne le pensez. Essayez encore.',
          ],
        _ => const [
            'So close! You are building the skill.',
            "You're closer than you think. Try one more round.",
          ],
      };

  static List<String> learningRoundLines(String l) => switch (l) {
        'hi' => const [
            'कठिन राउंड था, और इसी तरह प्रगति होती है।',
            'यह आपकी शुरुआती रेखा है। देखते हैं आप कितना आगे बढ़ते हैं।',
            '5 टास्क पूरे करें या 5 घंटे में हार्ट वापस पाएँ।',
          ],
        'gu' => const [
            'અઘરો રાઉન્ડ હતો, અને આ રીતે જ પ્રગતિ થાય છે.',
            'આ તમારી શરૂઆત છે. ચાલો જોઈએ તમે કેટલું આગળ વધો છો.',
            '5 ટાસ્ક પૂર્ણ કરો અથવા 5 કલાકમાં હાર્ટ પાછું મેળવો.',
          ],
        'es' => const [
            'Ronda difícil, y así es como se crece.',
            'Esta es tu línea de partida. Veamos cuánto avanzas.',
            'Completa 5 tareas o espera 5h para recuperar un corazón.',
          ],
        'fr' => const [
            'Série difficile, et c’est ainsi qu’on progresse.',
            'Voici votre point de départ. Voyons jusqu’où vous irez.',
            'Terminez 5 défis ou attendez 5h pour regagner un cœur.',
          ],
        _ => const [
            'Tough round, and that is how growth works.',
            "This is your starting line. Let's see how far you move.",
            'Finish 5 tasks or wait 5h to regenerate a heart.',
          ],
      };

  static List<String> winLines(String l) => switch (l) {
        'hi' => const [
            'शानदार काम! थोड़ी और मेहनत करें: एक कठिन राउंड आपको और आगे ले जाएगा।',
            'बेहतरीन स्कोर! अपनी सीमा आगे बढ़ाने के लिए तैयार हैं?',
          ],
        'gu' => const [
            'શાબાશ! થોડી વધુ મહેનત: એક વધુ અઘરો રાઉન્ડ તમને આગળ લઈ જશે.',
            'શાનદાર સ્કોર! તમારી ક્ષમતા આગળ વધારવા તૈયાર છો?',
          ],
        'es' => const [
            '¡Gran trabajo! Pon un poco más de esfuerzo: una ronda difícil te llevará más lejos.',
            '¡Gran puntuación! ¿Listo para superar tu límite?',
          ],
        'fr' => const [
            'Bravo ! Un petit effort de plus : une série difficile vous mènera plus loin.',
            'Super score ! Prêt à repousser vos limites ?',
          ],
        _ => const [
            'Strong work! Put in a little more effort: one harder round can take you further.',
            'Great score. Ready to push your limit?',
          ],
      };

  static String perfectSessionLine(String l) => t(
        l,
        'Perfect! Try a hard-tier round and see how far you can go.',
        'बिल्कुल सटीक! कठिन स्तर का राउंड आज़माएँ और देखें आप कितनी दूर जाते हैं।',
        'બિલકુલ સચોટ! હાર્ડ રાઉન્ડ અજમાવો અને જુઓ કેટલું આગળ જાઓ છો.',
        '¡Perfecto! Prueba una ronda difícil y mira hasta dónde llegas.',
        'Parfait ! Essayez le niveau difficile pour voir jusqu’où vous allez.',
      );

  // Interactive Practice UX & Exercise Tutorials
  static String gotItBtn(String l) =>
      t(l, 'Got it', 'समझ गया', 'સમજાયું', 'Entendido', 'Compris');
  static String skipTipsBtn(String l) =>
      t(l, 'Skip tips', 'सुझाव छोड़ें', 'ટિપ્સ છોડો', 'Omitir', 'Ignorer');
  static String howToSolveTip(String l) =>
      t(l, 'How to solve', 'हल करने का तरीका', 'કેવી રીતે ઉકેલવું', 'Cómo resolver', 'Comment résoudre');

  static String reverseOrderTapHint(String l) => t(
        l,
        'Tap symbols below in REVERSE order (last shown first).',
        'नीचे दिए गए प्रतीकों को उल्टे क्रम में चुनें (आखिरी पहले)।',
        'નીચેના પ્રતીકોને ઊંધા ક્રમમાં ટૅપ કરો (છેલ્લું પહેલા).',
        'Toca los símbolos abajo en orden INVERSO (el último primero).',
        'Touchez les symboles dans l’ordre INVERSE (le dernier d’abord).',
      );
  static String reverseOrderSlotsLabel(String l) => t(
        l,
        'Your reversed sequence',
        'आपका उल्टा क्रम',
        'તમારો ઊંધો ક્રમ',
        'Tu secuencia inversa',
        'Votre séquence inversée',
      );
  static String reverseOrderUndo(String l) =>
      t(l, 'Undo', 'पूर्ववत', 'પાછું ખેંચો', 'Deshacer', 'Annuler');
  static String reverseOrderReset(String l) =>
      t(l, 'Reset', 'रीसेट', 'રીસેટ', 'Reiniciar', 'Réinitialiser');

  static String matchingPairsHint(String l) => t(
        l,
        'Tap an item on the left, then tap its matching partner on the right.',
        'बाईं ओर का आइटम चुनें, फिर दाईं ओर उसकी सही जोड़ी चुनें।',
        'ડાબી બાજુનું પદ પસંદ કરો, પછી જમણી બાજુ તેની યોગ્ય જોડી ટૅપ કરો.',
        'Toca un elemento a la izquierda y luego su pareja a la derecha.',
        'Touchez un élément à gauche, puis son correspondant à droite.',
      );
  static String matchingPairsProgress(String l, int done, int total) => t(
        l,
        'Matched $done of $total',
        '$done / $total जोड़ियाँ बनीं',
        '$done / $total જોડીઓ પૂર્ણ',
        '$done de $total emparejados',
        '$done sur $total associés',
      );
  static String clearPairsBtn(String l) =>
      t(l, 'Clear pairs', 'जोड़ियाँ साफ़ करें', 'જોડીઓ સાફ કરો', 'Limpiar pares', 'Effacer les paires');

  static String symbolHuntSelected(String l, int count) => t(
        l,
        'Selected: $count',
        'चुने गए: $count',
        'પસંદ કરેલ: $count',
        'Seleccionados: $count',
        'Sélectionnés : $count',
      );

  static String typeYourAnswer(String l) =>
      t(l, 'Type your answer', 'अपना उत्तर लिखें', 'તમારો જવાબ લખો', 'Escribe tu respuesta', 'Saisissez votre réponse');
  static String typeAnswerHint(String l) => t(
        l,
        'Single word or short answer matching the rule',
        'नियम से मेल खाने वाला सही शब्द लिखें',
        'નિયમ મુજબ યોગ્ય શબ્દ અથવા જવાબ લખો',
        'Palabra o respuesta corta según la regla',
        'Mot ou réponse courte correspondant à la règle',
      );
  static String typeNumberHint(String l) => t(
        l,
        'Enter the next value',
        'अगली संख्या लिखें',
        'આગળનો અંક લખો',
        'Ingresa el siguiente número',
        'Entrez la valeur suivante',
      );
  static String typeAnswerInstead(String l) => t(
        l,
        'Type answer',
        'टाइप करें',
        'લખીને જવાબ આપો',
        'Escribir respuesta',
        'Saisir la réponse',
      );
  static String chooseFromOptions(String l) => t(
        l,
        'Show options',
        'विकल्प दिखाएँ',
        'વિકલ્પો બતાવો',
        'Ver opciones',
        'Voir les choix',
      );

  static String hideHint(String l) =>
      t(l, 'Hide hint', 'संकेत छिपाएँ', 'હિન્ટ છુપાવો', 'Ocultar pista', 'Masquer l’indice');
  static String hintTokensLabel(String l, int count) =>
      t(l, 'Hint ($count)', 'संकेत ($count)', 'હિન્ટ ($count)', 'Pista ($count)', 'Indice ($count)');
  static String watchAndRemember(String l) => t(
        l,
        'Watch and remember...',
        'ध्यान से देखें और याद रखें...',
        'ધ્યાનથી જુઓ અને યાદ રાખો...',
        'Observa y recuerda...',
        'Observez et mémorisez...',
      );
  static String showSequenceAgain(String l) => t(
        l,
        'Show sequence again',
        'क्रम फिर से देखें',
        'ક્રમ ફરી જુઓ',
        'Ver secuencia otra vez',
        'Revoir la séquence',
      );
  static String seeResultsBtn(String l) =>
      t(l, 'SEE RESULTS', 'परिणाम देखें', 'પરિણામ જુઓ', 'VER RESULTADOS', 'VOIR LES RÉSULTATS');
  static String backToHomeBtn(String l) =>
      t(l, 'BACK TO HOME', 'होम पर वापस', 'હોમ પર પાછા', 'VOLVER AL INICIO', 'RETOUR À L’ACCUEIL');

  static String summaryStarsEarned(String l) =>
      t(l, 'Stars earned!', 'सितारे मिले!', 'સ્ટાર્સ મળ્યા!', '¡Estrellas ganadas!', 'Étoiles gagnées !');
  static String summaryPerfectRound(String l) =>
      t(l, 'Perfect round!', 'बिल्कुल सटीक राउंड!', 'સચોટ રાઉન્ડ!', '¡Ronda perfecta!', 'Manche parfaite !');
  static String summaryComplete(String l) =>
      t(l, 'Session complete!', 'सत्र पूरा हुआ!', 'સેશન પૂર્ણ!', '¡Sesión completada!', 'Session terminée !');
  static String summarySoClose(String l) =>
      t(l, 'So close!', 'बहुत करीब!', 'ખૂબ નજીક!', '¡Muy cerca!', 'Presque !');
  static String summaryLearningRound(String l) =>
      t(l, 'Learning round', 'सीखने का राउंड', 'શીખવાનો રાઉન્ડ', 'Ronda de práctica', 'Session d’apprentissage');
  static String beatMyScoreChallenge(String l) => t(
        l,
        'Beat My Score Challenge',
        'मेरा स्कोर चुनौती भेजें',
        'મારો સ્કોર ચેલેન્જ મોકલો',
        'Desafío: Supera mi puntuación',
        'Défi : Bats mon score',
      );
  static String shareStreakCard(String l) =>
      t(l, 'Share streak card', 'स्ट्रीक कार्ड साझा करें', 'સ્ટ્રીક કાર્ડ શેર કરો', 'Compartir tarjeta', 'Partager la série');
  static String harderRoundTitle(String l) =>
      t(l, 'Harder Round', 'कठिन राउंड', 'અઘરો રાઉન્ડ', 'Ronda difícil', 'Manche difficile');

  static String practiceAccuracyLabel(String l) =>
      t(l, 'Accuracy', 'सटीकता', 'ચોકસાઈ', 'Precisión', 'Précision');
  static String skillsPracticedLabel(String l) =>
      t(l, 'Skills practiced', 'अभ्यास किए गए कौशल', 'પ્રેક્ટિસ કરેલ કૌશલ્યો', 'Habilidades practicadas', 'Compétences pratiquées');
  static String formatsCompletedLabel(String l) =>
      t(l, 'Exercise formats', 'प्रश्नों के प्रकार', 'પ્રશ્નોના પ્રકાર', 'Formatos completados', 'Formats complétés');
  static String practiceDisclaimer(String l) => t(
        l,
        'Reflects your practice performance in this round, not a clinical test or IQ score.',
        'यह केवल इस अभ्यास सत्र के प्रदर्शन को दर्शाता है, कोई चिकित्सकीय या आधिकारिक IQ परीक्षण नहीं।',
        'આ માત્ર આ પ્રેક્ટિસ સેશનનું પ્રદર્શન દર્શાવે છે, ક્લિનિકલ અથવા સત્તાવાર IQ પરીક્ષણ નથી.',
        'Refleja tu rendimiento de práctica en esta ronda, no una medición clínica ni un diagnóstico de CI.',
        'Reflète uniquement votre performance d’entraînement sur cette manche, pas un test clinique de QI.',
      );

  static String resetExerciseTipsTitle(String l) =>
      t(l, 'Reset Exercise Tips', 'अभ्यास सुझाव रीसेट करें', 'પ્રશ્ન ટિપ્સ રીસેટ કરો', 'Restablecer consejos', 'Réinitialiser les conseils');
  static String resetExerciseTipsSub(String l) => t(
        l,
        'Show first-time tips again inside puzzle sessions',
        'सत्र के दौरान पहली बार वाले सुझाव फिर से दिखाएँ',
        'સેશન દરમિયાન પ્રથમ વખતની ટિપ્સ ફરીથી બતાવો',
        'Volver a mostrar los consejos iniciales en cada ejercicio',
        'Afficher à nouveau les astuces de première utilisation',
      );

  static String mechanicLabel(String l, String mechanicName) =>
      switch (mechanicName) {
        'chooseAnswer' =>
          t(l, 'Choice', 'चयन', 'પસંદગી', 'Elección', 'Choix'),
        'completePattern' =>
          t(l, 'Matrix Pattern', 'पैटर्न मैट्रिक्स', 'પેટર્ન મેટ્રિક્સ', 'Patrón', 'Matrice'),
        'numberSeries' =>
          t(l, 'Number Series', 'संख्या क्रम', 'સંખ્યા શ્રેણી', 'Serie numérica', 'Série'),
        'oddOneOut' =>
          t(l, 'Odd One Out', 'विषम चुनें', 'અલગ શોધો', 'Diferente', 'Intrus'),
        'wordMatch' =>
          t(l, 'Word Match', 'शब्द मिलान', 'શબ્દ જોડી', 'Palabras', 'Mots'),
        'memoryFlash' =>
          t(l, 'Memory Flash', 'स्मृति झलक', 'મેમરી ફ્લેશ', 'Memoria', 'Mémoire'),
        'reverseOrder' =>
          t(l, 'Reverse Builder', 'उल्टा क्रम', 'ઊંધો ક્રમ', 'Orden inverso', 'Ordre inverse'),
        'symbolHunt' =>
          t(l, 'Symbol Hunt', 'प्रतीक खोज', 'પ્રતીક શોધ', 'Búsqueda', 'Repérage'),
        'rotateAndFold' =>
          t(l, 'Spatial Rotate', 'घूर्णन व मोड़', 'ફેરવો અને જુઓ', 'Rotación', 'Rotation'),
        'matchingPairs' =>
          t(l, 'Matching Pairs', 'जोड़ी मिलान', 'જોડીઓ મિલાવો', 'Emparejar', 'Paires'),
        'quickLogic' =>
          t(l, 'Quick Logic', 'तर्क पहेली', 'ઝડપી તર્ક', 'Lógica', 'Logique'),
        'wordFluencyTyping' =>
          t(l, 'Active Recall', 'शब्द लेखन', 'સક્રિય યાદ', 'Escritura', 'Saisie'),
        _ => mechanicName,
      };

  static String mechanicTip(String l, String mechanicName) =>
      switch (mechanicName) {
        'completePattern' => t(
            l,
            'Scan rows and columns. Tap an option to preview how it fits in the ? tile.',
            'पंक्तियों और स्तंभों का नियम देखें। ? बॉक्स में जाँचने के लिए विकल्प पर टैप करें।',
            'હરોળ અને સ્તંભનો નિયમ જુઓ. ? ખાનામાં તપાસવા વિકલ્પ ટૅપ કરો.',
            'Observa filas y columnas. Toca una opción para previsualizarla en el cuadro ?.',
            'Observez lignes et colonnes. Touchez un choix pour le prévisualiser dans ?.',
          ),
        'numberSeries' => t(
            l,
            'Compare the step between neighbors, then pick an option or switch to Type answer.',
            'लगातार संख्याओं के बीच का अंतर देखें, फिर चुनें या खुद उत्तर टाइप करें।',
            'પાસેની સંખ્યાઓ વચ્ચેનો તફાવત જુઓ, પછી પસંદ કરો અથવા જવાબ લખો.',
            'Compara la diferencia entre números vecinos y elige o escribe la respuesta.',
            'Comparez l’écart entre les nombres puis choisissez ou saisissez la suite.',
          ),
        'oddOneOut' => t(
            l,
            'Three items follow a shared rule. Spot the one tile that breaks it.',
            'तीन विकल्प एक ही नियम का पालन करते हैं। जो अलग है उसे चुनें।',
            'ત્રણ વિકલ્પ એક સરખા નિયમ મુજબ છે. અલગ પડતું પદ શોધો.',
            'Tres elementos siguen la misma regla. Toca el único que no encaja.',
            'Trois éléments suivent la même règle. Touchez l’unique intrus.',
          ),
        'memoryFlash' => t(
            l,
            'Watch each flashed symbol closely, then recall the sequence in exact order.',
            'दिखाए गए प्रतीकों को ध्यान से देखें और बिल्कुल उसी क्रम में याद करें।',
            'દેખાતા પ્રતીકોને ધ્યાનથી જુઓ અને એ જ ક્રમમાં યાદ રાખો.',
            'Observa cada símbolo con atención y recuérdalo en el mismo orden.',
            'Observez attentivement chaque symbole puis retrouvez l’ordre exact.',
          ),
        'reverseOrder' => t(
            l,
            'Watch the sequence flash, then tap the tiles from LAST to FIRST to build it backwards.',
            'क्रम को देखें, फिर इसे उल्टे क्रम (आखिरी से पहले) में बनाने के लिए टाइल्स चुनें।',
            'ક્રમ જુઓ, પછી છેલ્લાથી પહેલા ક્રમમાં ટાઇલ્સ ટૅપ કરીને ઊંધો ક્રમ બનાવો.',
            'Observa la secuencia y toca las fichas del ÚLTIMO al PRIMERO.',
            'Observez la séquence puis touchez les tuiles du DERNIER au PREMIER.',
          ),
        'symbolHunt' => t(
            l,
            'Tap every matching target symbol in the grid before pressing Check.',
            'Check दबाने से पहले ग्रिड में सभी मेल खाने वाले प्रतीकों पर टैप करें।',
            'Check દબાવતા પહેલા ગ્રીડમાં મળતા દરેક પ્રતીકને ટૅપ કરો.',
            'Toca todos los símbolos objetivo en la cuadrícula antes de comprobar.',
            'Touchez chaque symbole cible dans la grille avant de vérifier.',
          ),
        'rotateAndFold' => t(
            l,
            'Drag or tap -90° / +90° to rotate the figure mentally, then select the result.',
            'आकृति को घुमाने के लिए स्वाइप करें या -90° / +90° दबाएँ, फिर सही विकल्प चुनें।',
            'આકૃતિ ફેરવવા સ્વાઇપ કરો અથવા -90° / +90° દબાવો, પછી યોગ્ય વિકલ્પ પસંદ કરો.',
            'Desliza o pulsa -90° / +90° para girar la figura y elige el resultado.',
            'Glissez ou touchez -90° / +90° pour faire pivoter la figure puis choisissez.',
          ),
        'matchingPairs' => t(
            l,
            'Tap an item on the left, then tap its matching partner on the right to link every pair.',
            'पहले बाईं ओर का आइटम चुनें, फिर दाईं ओर उसकी सही जोड़ी चुनकर सभी जोड़ियाँ मिलाएँ।',
            'ડાબી બાજુનું પદ ટૅપ કરો, પછી જમણી બાજુ તેની જોડી ટૅપ કરીને બધી જોડીઓ જોડો.',
            'Toca un elemento izquierdo y luego su pareja derecha para unir cada par.',
            'Touchez un élément à gauche puis son partenaire à droite pour tout relier.',
          ),
        'wordFluencyTyping' => t(
            l,
            'Recall a valid word from memory and type it in the box. Minor typos are forgiven.',
            'नियम के अनुसार शब्द याद करके बॉक्स में लिखें। हल्की टाइपिंग त्रुटि माफ़ है।',
            'નિયમ મુજબ શબ્દ યાદ કરીને બોક્સમાં લખો. નાની ટાઇપ ભૂલ ચાલશે.',
            'Recuerda una palabra válida y escríbela en el recuadro.',
            'Retrouvez un mot valide de mémoire et saisissez-le dans le champ.',
          ),
        _ => '',
      };
}
