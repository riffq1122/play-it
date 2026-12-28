import '../../../core/strings/app_locale.dart';
import '../../../core/strings/spin_wheel_strings.dart';
import '../models/spin_wheel_models.dart';

const List<SpinWheelItem> _partyItemsId = [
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
    text: 'Tiru gaya ngomong dr.Doom selama 1 putaran game',
    weight: 16,
  ),
];

const List<SpinWheelItem> _partyItemsEn = [
  SpinWheelItem(
    id: 'party_1',
    text: '3 silly wishes for the winner',
    weight: 16,
  ),
  SpinWheelItem(
    id: 'party_2',
    text: 'Free pass from penalty',
    weight: 10,
  ),
  SpinWheelItem(
    id: 'party_3',
    text: 'Free pass for 2 games',
    weight: 5,
  ),
  SpinWheelItem(
    id: 'party_4',
    text: 'Reverse penalty onto winner',
    weight: 5,
  ),
  SpinWheelItem(
    id: 'party_5',
    text: 'Recreate a random friend\'s story',
    weight: 16,
  ),
  SpinWheelItem(
    id: 'party_6',
    text: 'No talking or laughing for 1 round',
    weight: 16,
  ),
  SpinWheelItem(
    id: 'party_7',
    text: 'Switch voice (dramatic, baby, posh)',
    weight: 16,
  ),
  SpinWheelItem(
    id: 'party_8',
    text: 'Imitate Dr.Doom\'s voice for 1 round',
    weight: 16,
  ),
];

const List<SpinWheelItem> _todMiniItemsId = [
  SpinWheelItem(id: 'tod_1', text: 'Jujur: crush terakhir'),
  SpinWheelItem(id: 'tod_2', text: 'Berani: suara lucu'),
  SpinWheelItem(id: 'tod_3', text: 'Jujur: rahasia kecil'),
  SpinWheelItem(id: 'tod_4', text: 'Berani: pose patung'),
  SpinWheelItem(id: 'tod_5', text: 'Jujur: kebiasaan unik'),
  SpinWheelItem(id: 'tod_6', text: 'Berani: gaya seleb'),
  SpinWheelItem(id: 'tod_7', text: 'Jujur: hal paling lucu'),
  SpinWheelItem(id: 'tod_8', text: 'Berani: baca chat akhir'),
];

const List<SpinWheelItem> _todMiniItemsEn = [
  SpinWheelItem(id: 'tod_1', text: 'Truth: last crush'),
  SpinWheelItem(id: 'tod_2', text: 'Dare: funny voice'),
  SpinWheelItem(id: 'tod_3', text: 'Truth: little secret'),
  SpinWheelItem(id: 'tod_4', text: 'Dare: statue pose'),
  SpinWheelItem(id: 'tod_5', text: 'Truth: weird habit'),
  SpinWheelItem(id: 'tod_6', text: 'Dare: celeb walk'),
  SpinWheelItem(id: 'tod_7', text: 'Truth: funniest fail'),
  SpinWheelItem(id: 'tod_8', text: 'Dare: read last text'),
];

const List<SpinWheelItem> _hangoutItemsId = [
  SpinWheelItem(id: 'hang_1', text: 'Bayar parkir'),
  SpinWheelItem(id: 'hang_2', text: 'Pesan makanan'),
  SpinWheelItem(id: 'hang_3', text: 'Pilih tempat makan'),
  SpinWheelItem(id: 'hang_4', text: 'Traktir es teh'),
  SpinWheelItem(id: 'hang_5', text: 'Ambilkan tisu'),
  SpinWheelItem(id: 'hang_6', text: 'Aman kali ini'),
];

const List<SpinWheelItem> _hangoutItemsEn = [
  SpinWheelItem(id: 'hang_1', text: 'Cover parking fee'),
  SpinWheelItem(id: 'hang_2', text: 'Order for the table'),
  SpinWheelItem(id: 'hang_3', text: 'Pick the next spot'),
  SpinWheelItem(id: 'hang_4', text: 'Treat iced tea'),
  SpinWheelItem(id: 'hang_5', text: 'Grab napkins for all'),
  SpinWheelItem(id: 'hang_6', text: 'Safe this round'),
];

List<SpinWheelPreset> get defaultSpinWheelPresets {
  final isEn = AppLocale.isEnglish;
  return [
    SpinWheelPreset(
      id: 'party',
      title: SpinWheelStrings.presetPartyTitle,
      subtitle: SpinWheelStrings.presetPartySubtitle,
      items: isEn ? _partyItemsEn : _partyItemsId,
    ),
    SpinWheelPreset(
      id: 'tod_mini',
      title: SpinWheelStrings.presetTodTitle,
      subtitle: SpinWheelStrings.presetTodSubtitle,
      items: isEn ? _todMiniItemsEn : _todMiniItemsId,
    ),
    SpinWheelPreset(
      id: 'hangout',
      title: SpinWheelStrings.presetHangoutTitle,
      subtitle: SpinWheelStrings.presetHangoutSubtitle,
      items: isEn ? _hangoutItemsEn : _hangoutItemsId,
    ),
  ];
}
