const languages = ['en', 'vi', 'es', 'pt', 'id', 'ja', 'ko', 'fr'];
const languageNames = ['English', 'Tiếng Việt', 'Español', 'Português', 'Bahasa Indonesia', '日本語', '한국어', 'Français'];

// Every row follows the order of [languages].
const _t = <String, List<String>>{
  'tab_world': ['World', 'Thế giới', 'Mundo', 'Mundo', 'Dunia', '世界', '세계', 'Monde'],
  'tab_sounds': ['Sounds', 'Âm thanh', 'Sonidos', 'Sons', 'Suara', 'サウンド', '소리', 'Sons'],
  'tab_mixes': ['My mixes', 'Của tôi', 'Mis mezclas', 'Meus mixes', 'Campuranku', 'マイミックス', '내 믹스', 'Mes mix'],
  'world_hint': ['Where do you want to fall asleep tonight?', 'Đêm nay bạn muốn ngủ ở đâu?', '¿Dónde quieres dormirte esta noche?', 'Onde você quer adormecer hoje?', 'Mau tidur di mana malam ini?', '今夜はどこで眠りますか？', '오늘 밤은 어디서 잠들까요?', 'Où voulez-vous vous endormir ce soir ?'],
  'g_nature': ['Nature', 'Thiên nhiên', 'Naturaleza', 'Natureza', 'Alam', '自然', '자연', 'Nature'],
  'g_noise': ['Steady sounds', 'Âm thanh đều', 'Sonidos constantes', 'Sons constantes', 'Suara stabil', '一定の音', '일정한 소리', 'Sons continus'],
  'g_world': ['From around the world', 'Từ khắp thế giới', 'De todo el mundo', 'Do mundo todo', 'Dari seluruh dunia', '世界の音', '세계의 소리', 'Du monde entier'],
  'my_mix': ['My mix', 'Bản trộn của tôi', 'Mi mezcla', 'Meu mix', 'Campuranku', 'マイミックス', '내 믹스', 'Mon mix'],
  'mixer': ['Volume', 'Âm lượng', 'Volumen', 'Volume', 'Volume', '音量', '음량', 'Volume'],
  'timer': ['Sleep timer', 'Hẹn giờ tắt', 'Temporizador', 'Timer', 'Pengatur waktu tidur', 'スリープタイマー', '취침 타이머', 'Minuterie'],
  'timer_off': ['No timer', 'Không hẹn giờ', 'Sin temporizador', 'Sem timer', 'Tanpa pengatur waktu', 'タイマーなし', '타이머 없음', 'Sans minuterie'],
  'timer_note': ['The sound fades out softly at the end.', 'Âm thanh sẽ nhỏ dần rồi tắt.', 'El sonido se apaga poco a poco.', 'O som diminui aos poucos até parar.', 'Suara mengecil perlahan lalu berhenti.', '最後に音がゆっくり小さくなります。', '끝날 때 소리가 서서히 작아집니다.', 'Le son baisse doucement à la fin.'],
  'min': ['{n} min', '{n} phút', '{n} min', '{n} min', '{n} mnt', '{n}分', '{n}분', '{n} min'],
  'hour': ['{n} h', '{n} giờ', '{n} h', '{n} h', '{n} jam', '{n}時間', '{n}시간', '{n} h'],
  'play': ['Play', 'Phát', 'Reproducir', 'Tocar', 'Putar', '再生', '재생', 'Lire'],
  'pause': ['Pause', 'Tạm dừng', 'Pausar', 'Pausar', 'Jeda', '一時停止', '일시정지', 'Pause'],
  'save': ['Save', 'Lưu', 'Guardar', 'Salvar', 'Simpan', '保存', '저장', 'Enregistrer'],
  'save_mix': ['Save this mix', 'Lưu bản trộn này', 'Guardar esta mezcla', 'Salvar este mix', 'Simpan campuran ini', 'このミックスを保存', '이 믹스 저장', 'Enregistrer ce mix'],
  'mix_name': ['Mix name', 'Tên bản trộn', 'Nombre de la mezcla', 'Nome do mix', 'Nama campuran', 'ミックスの名前', '믹스 이름', 'Nom du mix'],
  'saved': ['Saved to My mixes', 'Đã lưu vào mục Của tôi', 'Guardado en Mis mezclas', 'Salvo em Meus mixes', 'Disimpan di Campuranku', 'マイミックスに保存しました', '내 믹스에 저장했습니다', 'Enregistré dans Mes mix'],
  'no_mixes': ['Mix up to 5 sounds, then save them here.', 'Trộn tối đa 5 âm thanh rồi lưu vào đây.', 'Mezcla hasta 5 sonidos y guárdalos aquí.', 'Misture até 5 sons e salve aqui.', 'Campur hingga 5 suara, lalu simpan di sini.', '5つまでの音を混ぜて、ここに保存できます。', '최대 5개의 소리를 섞어 여기에 저장하세요.', 'Mélangez jusqu’à 5 sons, puis enregistrez-les ici.'],
  'full': ['Up to 5 sounds at once. Turn one off first.', 'Chỉ trộn được 5 âm thanh. Hãy tắt bớt một cái.', 'Máximo 5 sonidos. Apaga uno primero.', 'Máximo de 5 sons. Desligue um primeiro.', 'Maksimal 5 suara. Matikan satu dulu.', '同時に5つまでです。先に1つ止めてください。', '동시에 5개까지예요. 먼저 하나를 꺼 주세요.', '5 sons au maximum. Coupez-en un d’abord.'],
  'delete': ['Delete', 'Xóa', 'Eliminar', 'Excluir', 'Hapus', '削除', '삭제', 'Supprimer'],
  'unlock_title': ['Open {name}', 'Mở {name}', 'Abrir {name}', 'Abrir {name}', 'Buka {name}', '「{name}」を開く', '{name} 열기', 'Ouvrir {name}'],
  'unlock_body': ['Watch one short video ad to use it free for 24 hours. It will not stop while you sleep.', 'Xem một video quảng cáo ngắn để dùng miễn phí trong 24 giờ. Âm thanh sẽ không tắt giữa lúc bạn ngủ.', 'Mira un anuncio corto y úsalo gratis durante 24 horas. No se detendrá mientras duermes.', 'Veja um anúncio curto e use grátis por 24 horas. Não vai parar enquanto você dorme.', 'Tonton satu iklan video singkat untuk memakainya gratis selama 24 jam. Suara tidak akan berhenti saat kamu tidur.', '短い動画広告を1本見ると、24時間無料で使えます。眠っている間に止まることはありません。', '짧은 동영상 광고 하나를 보면 24시간 무료로 쓸 수 있어요. 자는 동안 멈추지 않습니다.', 'Regardez une courte publicité vidéo pour l’utiliser gratuitement pendant 24 heures. Le son ne s’arrêtera pas pendant votre sommeil.'],
  'watch': ['Watch video', 'Xem video', 'Ver vídeo', 'Ver vídeo', 'Tonton video', '動画を見る', '동영상 보기', 'Voir la vidéo'],
  'not_now': ['Not now', 'Để sau', 'Ahora no', 'Agora não', 'Nanti saja', '今はしない', '나중에', 'Plus tard'],
  'no_video': ['No video right now, so this one is on us.', 'Hiện chưa có video, bạn cứ dùng miễn phí nhé.', 'Ahora no hay vídeos: esta vez invita la casa.', 'Nenhum vídeo agora, então esta é por nossa conta.', 'Belum ada video, jadi kali ini gratis.', '今は動画がないため、今回は無料で開きます。', '지금은 동영상이 없어 이번엔 무료로 열어 드려요.', 'Pas de vidéo pour l’instant : c’est offert.'],
  'skipped': ['The video was closed early, so it stays locked.', 'Video bị đóng sớm nên âm thanh chưa được mở.', 'Cerraste el vídeo antes de tiempo, sigue bloqueado.', 'O vídeo foi fechado antes do fim, continua bloqueado.', 'Video ditutup terlalu cepat, jadi masih terkunci.', '動画が途中で閉じられたため、まだ開いていません。', '동영상을 끝까지 보지 않아 아직 잠겨 있어요.', 'La vidéo a été fermée trop tôt, le son reste verrouillé.'],
  'settings': ['Settings', 'Cài đặt', 'Ajustes', 'Configurações', 'Pengaturan', '設定', '설정', 'Réglages'],
  'language': ['Language', 'Ngôn ngữ', 'Idioma', 'Idioma', 'Bahasa', '言語', '언어', 'Langue'],
  'system': ['Same as phone', 'Theo điện thoại', 'Igual que el teléfono', 'Igual ao telefone', 'Sama dengan ponsel', '端末と同じ', '휴대전화와 동일', 'Comme le téléphone'],
  'privacy': ['Privacy policy', 'Chính sách quyền riêng tư', 'Política de privacidad', 'Política de privacidade', 'Kebijakan privasi', 'プライバシーポリシー', '개인정보처리방침', 'Politique de confidentialité'],
  'ad_choices': ['Ad privacy choices', 'Lựa chọn riêng tư về quảng cáo', 'Opciones de privacidad de anuncios', 'Opções de privacidade de anúncios', 'Pilihan privasi iklan', '広告のプライバシー設定', '광고 개인정보 선택', 'Choix de confidentialité des publicités'],

  's_rain': ['Soft rain', 'Mưa nhẹ', 'Lluvia suave', 'Chuva leve', 'Hujan lembut', 'やさしい雨', '잔잔한 비', 'Pluie douce'],
  's_heavy_rain': ['Thunderstorm', 'Mưa giông', 'Tormenta', 'Tempestade', 'Badai petir', '雷雨', '뇌우', 'Orage'],
  's_waves': ['Ocean waves', 'Sóng biển', 'Olas del mar', 'Ondas do mar', 'Ombak laut', '波の音', '파도', 'Vagues'],
  's_stream': ['Stream', 'Suối chảy', 'Arroyo', 'Riacho', 'Sungai kecil', '小川', '시냇물', 'Ruisseau'],
  's_wind': ['Wind', 'Gió', 'Viento', 'Vento', 'Angin', '風', '바람', 'Vent'],
  's_campfire': ['Campfire', 'Lửa trại', 'Hoguera', 'Fogueira', 'Api unggun', '焚き火', '모닥불', 'Feu de camp'],
  's_fan': ['Desk fan', 'Quạt máy', 'Ventilador', 'Ventilador', 'Kipas angin', '扇風機', '선풍기', 'Ventilateur'],
  's_white_noise': ['White noise', 'Tiếng ồn trắng', 'Ruido blanco', 'Ruído branco', 'Derau putih', 'ホワイトノイズ', '백색소음', 'Bruit blanc'],
  's_pink_noise': ['Pink noise', 'Tiếng ồn hồng', 'Ruido rosa', 'Ruído rosa', 'Derau merah muda', 'ピンクノイズ', '핑크 노이즈', 'Bruit rose'],
  's_brown_noise': ['Brown noise', 'Tiếng ồn nâu', 'Ruido marrón', 'Ruído marrom', 'Derau cokelat', 'ブラウンノイズ', '브라운 노이즈', 'Bruit brun'],
  's_tin_roof': ['Rain on a tin roof', 'Mưa trên mái tôn', 'Lluvia en techo de chapa', 'Chuva no telhado de zinco', 'Hujan di atap seng', 'トタン屋根の雨', '양철 지붕의 비', 'Pluie sur toit de tôle'],
  's_paddy_frogs': ['Rice field frogs', 'Ếch nhái đồng ruộng', 'Ranas del arrozal', 'Sapos do arrozal', 'Katak sawah', '田んぼのカエル', '논개구리', 'Grenouilles des rizières'],
  's_furin': ['Furin wind chime', 'Chuông gió Furin', 'Campanilla furin', 'Sino de vento furin', 'Lonceng angin furin', '風鈴', '후린 풍경', 'Carillon furin'],
  's_shishi_odoshi': ['Bamboo fountain', 'Ống tre gõ nước', 'Fuente de bambú', 'Fonte de bambu', 'Pancuran bambu', 'ししおどし', '시시오도시', 'Fontaine de bambou'],
  's_higurashi': ['Evening cicadas', 'Ve sầu chiều tối', 'Cigarras al atardecer', 'Cigarras do entardecer', 'Tonggeret senja', 'ひぐらし', '저녁매미', 'Cigales du soir'],
  's_temple_wind_bell': ['Temple wind bell', 'Chuông gió chùa', 'Campanilla de templo', 'Sino de templo', 'Lonceng kuil', '寺の風鐸', '산사 풍경', 'Clochette de temple'],
  's_gamelan': ['Gamelan', 'Gamelan', 'Gamelán', 'Gamelão', 'Gamelan', 'ガムラン', '가믈란', 'Gamelan'],
  's_ceiling_fan': ['Ceiling fan', 'Quạt trần', 'Ventilador de techo', 'Ventilador de teto', 'Kipas langit-langit', '天井扇', '실링팬', 'Ventilateur de plafond'],
  's_tanpura': ['Tanpura', 'Đàn tanpura', 'Tanpura', 'Tanpura', 'Tanpura', 'タンプーラ', '탄푸라', 'Tanpura'],
  's_singing_bowl': ['Singing bowl', 'Chuông xoay Himalaya', 'Cuenco tibetano', 'Tigela tibetana', 'Mangkuk bernyanyi', 'シンギングボウル', '싱잉볼', 'Bol chantant'],
  's_coqui': ['Coquí frogs', 'Ếch coquí', 'Coquíes', 'Rãs coquí', 'Katak coquí', 'コキーコヤスガエル', '코키 개구리', 'Grenouilles coquí'],
  's_rainforest': ['Rainforest night', 'Đêm rừng mưa', 'Noche en la selva', 'Noite na floresta', 'Malam hutan hujan', '熱帯雨林の夜', '열대우림의 밤', 'Nuit en forêt tropicale'],
  's_med_cicadas': ['Seaside cicadas', 'Ve sầu bên biển', 'Chicharras junto al mar', 'Cigarras à beira-mar', 'Tonggeret tepi laut', '海辺のセミ', '바닷가 매미', 'Cigales en bord de mer'],
  's_cowbells': ['Alpine cowbells', 'Chuông bò núi Alps', 'Cencerros alpinos', 'Sinos de vaca alpinos', 'Lonceng sapi Alpen', 'アルプスのカウベル', '알프스 소방울', 'Cloches des alpages'],
  's_sauna': ['Wood sauna', 'Xông hơi lò củi', 'Sauna de leña', 'Sauna a lenha', 'Sauna kayu', '薪サウナ', '장작 사우나', 'Sauna au feu de bois'],
  's_night_train': ['Night train', 'Tàu đêm', 'Tren nocturno', 'Trem noturno', 'Kereta malam', '夜汽車', '밤 기차', 'Train de nuit'],
  's_crickets': ['Crickets', 'Dế kêu', 'Grillos', 'Grilos', 'Jangkrik', 'コオロギ', '귀뚜라미', 'Grillons'],
  's_window_rain': ['Rain on the window', 'Mưa bên cửa sổ', 'Lluvia en la ventana', 'Chuva na janela', 'Hujan di jendela', '窓辺の雨', '창가의 비', 'Pluie à la fenêtre'],
  's_mbira': ['Mbira', 'Đàn mbira', 'Mbira', 'Mbira', 'Mbira', 'ムビラ', '음비라', 'Mbira'],

  'c_VN': ['Vietnam', 'Việt Nam', 'Vietnam', 'Vietnã', 'Vietnam', 'ベトナム', '베트남', 'Vietnam'],
  'c_JP': ['Japan', 'Nhật Bản', 'Japón', 'Japão', 'Jepang', '日本', '일본', 'Japon'],
  'c_KR': ['South Korea', 'Hàn Quốc', 'Corea del Sur', 'Coreia do Sul', 'Korea Selatan', '韓国', '대한민국', 'Corée du Sud'],
  'c_ID': ['Indonesia', 'Indonesia', 'Indonesia', 'Indonésia', 'Indonesia', 'インドネシア', '인도네시아', 'Indonésie'],
  'c_IN': ['India', 'Ấn Độ', 'India', 'Índia', 'India', 'インド', '인도', 'Inde'],
  'c_NP': ['Nepal', 'Nepal', 'Nepal', 'Nepal', 'Nepal', 'ネパール', '네팔', 'Népal'],
  'c_PR': ['Puerto Rico', 'Puerto Rico', 'Puerto Rico', 'Porto Rico', 'Puerto Riko', 'プエルトリコ', '푸에르토리코', 'Porto Rico'],
  'c_BR': ['Brazil', 'Brazil', 'Brasil', 'Brasil', 'Brasil', 'ブラジル', '브라질', 'Brésil'],
  'c_ES': ['Spain', 'Tây Ban Nha', 'España', 'Espanha', 'Spanyol', 'スペイン', '스페인', 'Espagne'],
  'c_CH': ['Switzerland', 'Thụy Sĩ', 'Suiza', 'Suíça', 'Swiss', 'スイス', '스위스', 'Suisse'],
  'c_FI': ['Finland', 'Phần Lan', 'Finlandia', 'Finlândia', 'Finlandia', 'フィンランド', '핀란드', 'Finlande'],
  'c_GB': ['United Kingdom', 'Vương quốc Anh', 'Reino Unido', 'Reino Unido', 'Britania Raya', 'イギリス', '영국', 'Royaume-Uni'],
  'c_US': ['United States', 'Hoa Kỳ', 'Estados Unidos', 'Estados Unidos', 'Amerika Serikat', 'アメリカ', '미국', 'États-Unis'],
  'c_ZW': ['Zimbabwe', 'Zimbabwe', 'Zimbabue', 'Zimbábue', 'Zimbabwe', 'ジンバブエ', '짐바브웨', 'Zimbabwe'],

  'n_VN': ['Tin roof in the rice fields', 'Mái tôn giữa đồng lúa', 'Techo de chapa entre arrozales', 'Telhado de zinco no arrozal', 'Atap seng di tengah sawah', '田んぼのトタン屋根', '논 가운데 양철 지붕', 'Toit de tôle dans les rizières'],
  'n_JP': ['Summer garden at dusk', 'Khu vườn mùa hè lúc chạng vạng', 'Jardín de verano al anochecer', 'Jardim de verão ao anoitecer', 'Taman musim panas saat senja', '夏の庭の夕暮れ', '여름 정원의 해질녘', 'Jardin d’été au crépuscule'],
  'n_KR': ['Mountain temple breeze', 'Gió chùa trên núi', 'Brisa en el templo de montaña', 'Brisa no templo da montanha', 'Angin kuil pegunungan', '山寺のそよ風', '산사의 바람', 'Brise au temple de montagne'],
  'n_ID': ['Gamelan in the rain', 'Gamelan trong mưa', 'Gamelán bajo la lluvia', 'Gamelão na chuva', 'Gamelan di kala hujan', '雨のガムラン', '빗속의 가믈란', 'Gamelan sous la pluie'],
  'n_IN': ['Monsoon under the fan', 'Mùa mưa dưới quạt trần', 'Monzón bajo el ventilador', 'Monção sob o ventilador', 'Musim hujan di bawah kipas', '天井扇とモンスーン', '실링팬 아래 몬순', 'Mousson sous le ventilateur'],
  'n_NP': ['Himalayan singing bowl', 'Chuông xoay trên Himalaya', 'Cuenco del Himalaya', 'Tigela do Himalaia', 'Mangkuk Himalaya', 'ヒマラヤの響き', '히말라야의 울림', 'Bol de l’Himalaya'],
  'n_PR': ['Coquí night', 'Đêm ếch coquí', 'Noche de coquíes', 'Noite dos coquís', 'Malam coquí', 'コキーの夜', '코키의 밤', 'Nuit des coquís'],
  'n_BR': ['Deep in the Amazon', 'Giữa rừng Amazon', 'En lo profundo del Amazonas', 'No coração da Amazônia', 'Di dalam hutan Amazon', 'アマゾンの奥地', '아마존 깊은 곳', 'Au cœur de l’Amazonie'],
  'n_ES': ['Mediterranean cove', 'Vịnh nhỏ Địa Trung Hải', 'Cala mediterránea', 'Enseada mediterrânea', 'Teluk Mediterania', '地中海の入り江', '지중해의 작은 만', 'Crique méditerranéenne'],
  'n_CH': ['Alpine meadow', 'Đồng cỏ núi Alps', 'Pradera alpina', 'Campo alpino', 'Padang rumput Alpen', 'アルプスの牧草地', '알프스 초원', 'Alpage'],
  'n_FI': ['Sauna by the lake', 'Xông hơi bên hồ', 'Sauna junto al lago', 'Sauna à beira do lago', 'Sauna di tepi danau', '湖畔のサウナ', '호숫가 사우나', 'Sauna au bord du lac'],
  'n_GB': ['Rainy cottage', 'Nhà nhỏ ngày mưa', 'Cabaña lluviosa', 'Chalé em dia de chuva', 'Pondok di hari hujan', '雨のコテージ', '비 오는 오두막', 'Cottage sous la pluie'],
  'n_US': ['Night train west', 'Tàu đêm về miền Tây', 'Tren nocturno al oeste', 'Trem noturno para o oeste', 'Kereta malam ke barat', '西へ向かう夜汽車', '서부행 밤 기차', 'Train de nuit vers l’Ouest'],
  'n_ZW': ['Mbira by starlight', 'Đàn mbira dưới trời sao', 'Mbira a la luz de las estrellas', 'Mbira sob as estrelas', 'Mbira di bawah bintang', '星空のムビラ', '별빛 아래 음비라', 'Mbira sous les étoiles'],
};

Map<String, List<String>> get allStrings => _t;

class L {
  final int _i;
  L(String code) : _i = languages.contains(code) ? languages.indexOf(code) : 0;
  String get code => languages[_i];
  String call(String key, [Map<String, String> args = const {}]) {
    var s = _t[key]![_i];
    args.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  String duration(Duration d) => d.inMinutes < 60 || d.inMinutes % 60 != 0
      ? call('min', {'n': '${d.inMinutes}'})
      : call('hour', {'n': '${d.inHours}'});
}
