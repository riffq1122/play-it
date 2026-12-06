import '../../../core/strings/spin_wheel_strings.dart';
import '../models/spin_wheel_models.dart';

const List<SpinWheelPreset> defaultSpinWheelPresets = [
  SpinWheelPreset(
    id: 'party',
    title: SpinWheelStrings.presetPartyTitle,
    subtitle: SpinWheelStrings.presetPartySubtitle,
    items: [
      SpinWheelItem(id: 'party_1', text: 'Nyanyi 10 detik'),
      SpinWheelItem(id: 'party_2', text: 'Joget bebas'),
      SpinWheelItem(id: 'party_3', text: 'Traktir minuman'),
      SpinWheelItem(id: 'party_4', text: 'Tirukan teman'),
      SpinWheelItem(id: 'party_5', text: 'Cerita memalukan'),
      SpinWheelItem(id: 'party_6', text: 'Push up 10 kali'),
      SpinWheelItem(id: 'party_7', text: 'Puji orang kanan'),
      SpinWheelItem(id: 'party_8', text: 'Bebas hukuman'),
    ],
  ),
  SpinWheelPreset(
    id: 'tod_mini',
    title: SpinWheelStrings.presetTodTitle,
    subtitle: SpinWheelStrings.presetTodSubtitle,
    items: [
      SpinWheelItem(id: 'tod_1', text: 'Jujur: crush terakhir'),
      SpinWheelItem(id: 'tod_2', text: 'Berani: suara lucu'),
      SpinWheelItem(id: 'tod_3', text: 'Jujur: rahasia kecil'),
      SpinWheelItem(id: 'tod_4', text: 'Berani: pose patung'),
      SpinWheelItem(id: 'tod_5', text: 'Jujur: kebiasaan unik'),
      SpinWheelItem(id: 'tod_6', text: 'Berani: gaya seleb'),
      SpinWheelItem(id: 'tod_7', text: 'Jujur: hal paling lucu'),
      SpinWheelItem(id: 'tod_8', text: 'Berani: baca chat akhir'),
    ],
  ),
  SpinWheelPreset(
    id: 'hangout',
    title: SpinWheelStrings.presetHangoutTitle,
    subtitle: SpinWheelStrings.presetHangoutSubtitle,
    items: [
      SpinWheelItem(id: 'hang_1', text: 'Bayar parkir'),
      SpinWheelItem(id: 'hang_2', text: 'Pesan makanan'),
      SpinWheelItem(id: 'hang_3', text: 'Pilih tempat makan'),
      SpinWheelItem(id: 'hang_4', text: 'Traktir es teh'),
      SpinWheelItem(id: 'hang_5', text: 'Ambilkan tisu'),
      SpinWheelItem(id: 'hang_6', text: 'Aman kali ini'),
    ],
  ),
];
