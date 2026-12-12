/// Pilihan jeda pengingat yang bisa dipilih pengguna.
///
/// Semua berupa durasi relatif, bukan jam absolut, supaya notifikasi tetap
/// masuk akal dipakai kapan saja tanpa perlu tahu zona waktu perangkat.
enum ReminderOption {
  in5Minutes('5 menit', Duration(minutes: 5)),
  in15Minutes('15 menit', Duration(minutes: 15)),
  in30Minutes('30 menit', Duration(minutes: 30)),
  in1Hour('1 jam', Duration(hours: 1)),
  in3Hours('3 jam', Duration(hours: 3)),
  in1Day('1 hari', Duration(days: 1));

  const ReminderOption(this.label, this.duration);

  final String label;
  final Duration duration;
}
