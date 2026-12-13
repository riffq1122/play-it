import '../../../core/strings/spin_wheel_strings.dart';
import '../models/spin_wheel_models.dart';

const List<SpinWheelPreset> defaultSpinWheelPresets = [
  SpinWheelPreset(
    id: 'party',
    title: SpinWheelStrings.presetPartyTitle,
    subtitle: SpinWheelStrings.presetPartySubtitle,
    items: [
      SpinWheelItem(
        id: 'party_1',
        text: '3 Permintaan receh pemenang',
        weight: 16,
      ),
      SpinWheelItem(
        id: 'party_2',
        text: 'Bebas dari hukuman',
        weight: 10,
      ),
      SpinWheelItem(
        id: 'party_3',
        text: 'Bebas dari hukuman 2 game',
        weight: 5,
      ),
      SpinWheelItem(
        id: 'party_4',
        text: 'Bisa menghukum pemenang',
        weight: 5,
      ),
      SpinWheelItem(
        id: 'party_5',
        text: 'Recreate random story orang',
        weight: 16,
      ),
      SpinWheelItem(
        id: 'party_6',
        text: 'Gabole ngomong & ketawa selama 1 putaran game',
        weight: 16,
      ),
      SpinWheelItem(
        id: 'party_7',
        text: 'Ubah gaya bicara (dramatis, bayi, slay)',
        weight: 16,
      ),
      SpinWheelItem(
        id: 'party_8',
        text: 'Cosplay tokek',
        weight: 16,
      ),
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
