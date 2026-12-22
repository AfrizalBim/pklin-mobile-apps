enum StatusPresensi {
  hadir('Hadir'),
  izin('Izin'),
  sakit('Sakit'),
  alpha('Alpha');
  
  const StatusPresensi(this.label);
  final String label;
}