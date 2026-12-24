typedef Agenda = ({String judul, String isi, DateTime kapan});

/// H-3, H-1, dan hari H jam 09.00. Waktu yang sudah lewat dibuang.
List<Agenda> jadwalNotif({
  required String judul,
  required DateTime waktu,
  required Map<String, dynamic> pengaturan,
  DateTime? sekarang,
}) {
  if (pengaturan['notif'] == false) return [];
  final now = sekarang ?? DateTime.now();
  const opsi = {'h3': (3, '3 hari lagi'), 'h1': (1, 'Besok'), 'h0': (0, 'Hari ini')};
  return [
    for (final e in opsi.entries)
      if (pengaturan[e.key] != false &&
          DateTime(waktu.year, waktu.month, waktu.day - e.value.$1, 9).isAfter(now))
        (
          judul: judul,
          isi: '${e.value.$2} jadwalnya.',
          kapan: DateTime(waktu.year, waktu.month, waktu.day - e.value.$1, 9),
        ),
  ];
}
