# Tên (tối đa 30 ký tự) và mô tả ngắn (tối đa 80 ký tự) cho Google Play, theo từng ngôn ngữ.
LISTING = {
 'en': ('Rainmio: World Sleep Sounds', 'Fall asleep to rain, waves and night sounds from 14 countries. Works offline.'),
 'vi': ('Rainmio: Âm thanh ru ngủ', 'Tiếng mưa, sóng biển và âm thanh đêm của 14 nước. Dùng được khi không có mạng.'),
 'es': ('Rainmio: Sonidos para dormir', 'Lluvia, olas y sonidos nocturnos de 14 países para dormir. Sin conexión.'),
 'pt': ('Rainmio: Sons para dormir', 'Chuva, ondas e sons da noite de 14 países para dormir. Funciona offline.'),
 'id': ('Rainmio: Suara Pengantar Tidur', 'Hujan, ombak, dan suara malam dari 14 negara. Bisa dipakai offline.'),
 'ja': ('Rainmio：世界の睡眠音', '雨、波、風鈴など14か国の夜の音で眠る。オフラインで使えます。'),
 'ko': ('Rainmio: 세계의 수면 소리', '빗소리, 파도, 풍경 소리 등 14개국의 밤 소리. 오프라인에서도 재생됩니다.'),
 'fr': ('Rainmio : sons pour dormir', 'Pluie, vagues et sons nocturnes de 14 pays pour dormir. Fonctionne hors ligne.'),
}
if __name__ == '__main__':
    for k, (t, s) in LISTING.items():
        print(k, len(t), len(s)); assert len(t) <= 30 and len(s) <= 80, k
