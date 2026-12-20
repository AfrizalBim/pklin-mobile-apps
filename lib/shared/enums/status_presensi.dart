enum StatusPresensi {
  hadir('Hadir'),
  izin('Izin'),
  sakit('Sakit');

  const StatusPresensi(this.label);
  final String label;
}