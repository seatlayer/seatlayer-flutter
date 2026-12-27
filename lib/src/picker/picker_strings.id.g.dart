// GENERATED — do not edit.
//
// Source: design/locale_strings.json (id)
// Regenerate: dart run tool/gen_locale_strings.dart
//
// The wording is the SeatLayer runtime's own, so the drawn map and the native
// chrome around it say the same things in the same words.

import 'picker_strings.dart';

String _seatsLeftId(int count) => 'Sisa $count';

String _moreCountId(int count) => '+$count lainnya';

String _addMinutesId(int minutes) => '+$minutes menit';

String _fromPriceId(String money) => 'Mulai $money';

String _sightlineId(String metres) => '≈ $metres m ke panggung';

String _secureMoreAndCheckoutId(int count) => 'Amankan $count lagi & bayar';

String _accessFreeCountId(int count) => '$count kosong';

String _seatJustTakenByAnotherId(String label) =>
    'Kursi $label baru saja diambil pembeli lain.';

String _labelNoLongerAvailableId(String label) =>
    '$label sudah tidak tersedia. Pilih kursi lain.';

String _labelsNoLongerAvailableId(String labels) =>
    '$labels sudah tidak tersedia. Pilih kursi lain.';

String _couldNotFindSeatsTogetherId(int count) =>
    'Tidak ada $count kursi berdampingan. Coba kurangi jumlah kursi atau pilih jenis tiket lain.';

String _maxTicketsForOrderId(int count) =>
    'Anda bisa memilih maksimal $count tiket untuk pesanan ini.';

String _couldNotRemoveLabelId(String label) =>
    '$label gagal dihapus. Kursi yang Anda tahan tidak berubah.';

String _peekSecuredId(int count, String total) =>
    '✓ $count diamankan · $total. Anda belum ditagih';

String _venueMapId(String venue) => 'Denah kursi $venue';

String _accessibleStepId(int index, int total) => '$index dari $total';

String _chooseMinMaxGuestsId(int min, int max) =>
    'Pilih antara $min dan $max tamu.';

String _chooseMoreId(int count) => 'Pilih $count lagi';

String _seatsHeldForNeedMoreTimeId(String time) =>
    'Kursi Anda ditahan selama $time. Butuh waktu lebih?';

String _accessNeedWithCountId(String need, int count) => '$need · $count';

String _rowSeatId(String row, String seat) => 'Baris $row, kursi $seat';

String _rowSeatsId(String row, String seats) => 'Baris $row, kursi $seats';

String _placeSeatId(String place, String seat) => '$place, kursi $seat';

String _placeSeatsId(String place, String seats) => '$place, kursi $seats';

String _seatAloneId(String seat) => 'Kursi $seat';

String _seatsAloneId(String seats) => 'Kursi $seats';

String _seatRangeId(String from, String to) => '$from sampai $to';

String _listPairId(String first, String second) => '$first dan $second';

String _listMiddleId(String first, String second) => '$first, $second';

String _listLastId(String first, String second) => '$first, dan $second';

String _priceEachId(String price) => '$price per kursi';

String _perGuestPriceId(String price) => '$price per tamu';

String _addTableForId(int count) => 'Tambah meja untuk $count';

String _atThisTableId(int min, int max) => '$min sampai $max di meja ini';

String _wholeTableNoteId(String guests) =>
    '$guests. Tidak ada orang lain yang duduk di sini.';

String _keepGuestsId(String guests) => 'Pertahankan $guests';

String _changeGuestsId(String guests) => 'Ubah ke $guests';

String _ticketCountId(int count) => '$count tiket';

String _findBestSeatsId(int count) => 'Cari $count kursi terbaik';

String _reselectSeatsId(int count) => 'Pilih lagi';

String _seatsFreeId(int count) => '$count kursi';

String _seatsLeftInSectionId(int count) => 'Sisa $count kursi';

String _holdLapsedStillFreeId(int count) =>
    'Waktu tahan habis saat Anda tidak aktif. Kursi Anda masih kosong.';

String _holdLapsedSomeTakenId(int count) =>
    'Waktu tahan habis saat Anda tidak aktif, dan $count kursi sudah diambil orang lain. Sisanya masih kosong.';

String _holdLapsedAllTakenId(int count) =>
    'Waktu tahan habis saat Anda tidak aktif, dan kursi Anda sudah diambil orang lain.';

String _accessibleSectionsId(int count) => '$count bagian';

String _placesAvailableId(int count) => '$count tempat tersedia saat ini';

String _removeTicketsId(int count) => 'Hapus $count tiket';

String _holdMinutesLeftId(int count) => 'Sisa $count menit';

String _holdSecondsLeftId(int count) => 'Sisa $count detik';

String _holdLapsedBodyId(int count) =>
    'Kursi tersebut ditahan selama $count menit.';

String _seatsNotRecoveredId(int count) =>
    '$count kursi tidak bisa ditahan kembali';

String _activeFiltersId(int count) => '$count filter';

String _accessibilityFiltersActiveId(int count) =>
    '$count filter aksesibilitas aktif';

String _onlyLeftId(int count) => 'Sisa $count kursi';

String _maintenancePausedId(int count) =>
    'Pemesanan dihentikan sementara untuk pemeliharaan. Silakan coba lagi dalam sekitar $count menit.';

String _addSeatsId(int count) => 'Tambah $count kursi';

String _removeSeatsId(int count) => 'Hapus $count kursi';

String _soldTogetherId(int count) => '$count kursi ini dijual bersama.';

String _guestCountId(int count) => '$count tamu';

String _salesCloseHeldId(int count) =>
    '$count kursi Anda masih ditahan untuk Anda. Selesaikan pembayaran agar tetap menjadi milik Anda.';

String _addTicketsForId(int count, String price) =>
    'Tambah $count tiket · $price';

String _continueWithTotalId(String money) => 'Lanjut \u00b7 $money';

/// The `id` defaults for the native picker chrome.
const SeatLayerPickerStrings seatLayerPickerStringsId = SeatLayerPickerStrings(
  close: 'Tutup',
  overview: 'Venue',
  backToVenue: 'Kembali ke venue',
  cancel: 'Batal',
  select: 'Pilih',
  removeSeat: 'Hapus kursi',
  viewFromHere: 'Pandangan dari sini',
  openVenue360: 'Buka foto venue 360°',
  recentre: 'Kembalikan fokus ke panggung',
  viewFromYourSeat: 'pandangan dari kursi Anda',
  emptyTrayHint:
      'Ketuk kursi di denah, atau biarkan kami memilihkan kursi terbaik yang tersedia.',
  anyTicketType: 'Jenis tiket apa saja',
  anyVenueZone: 'Zona mana saja',
  bestSeats: 'Kursi terbaik',
  showLess: 'Tampilkan lebih sedikit',
  undo: 'Urungkan',
  holdAndCheckout: 'Tahan kursi & bayar',
  poweredBy: 'Didukung oleh SeatLayer',
  testMode: 'Mode uji',
  accessibility: 'Opsi aksesibilitas dan warna',
  accessibilityTitle: 'Opsi aksesibilitas dan warna',
  fitVenue: 'Tampilkan seluruh venue',
  fitWholeVenue: 'Tampilkan seluruh venue',
  loading: 'Memuat denah kursi…',
  errorMessage: 'Denah kursi gagal dimuat',
  retry: 'Coba lagi',
  accessRefresh: 'Muat ulang',
  noSeatsSelected: 'Belum ada kursi dipilih',
  findBestSeatsCta: 'Cari kursi terbaik',
  organizerNote: 'Catatan penyelenggara',
  accessiblePhysicalSeat: 'Kursi fisik yang aksesibel',
  emptyWheelchairSpace: 'Tempat kursi roda kosong',
  findSeatsTogether: 'Cari kursi berdampingan',
  aboutBestSeats: 'Tentang mencari kursi berdampingan',
  closestGroupChosenInstantly:
      'Kelompok kursi terdekat yang tersedia, langsung dipilihkan.',
  hideLimitedView: 'Sembunyikan kursi berpandangan terbatas',
  colorblindSafe: 'Warna ramah buta warna',
  notAvailable: 'Tidak tersedia',
  viewGroupTitle: 'TAMPILAN',
  restrictedView: 'Pandangan terbatas',
  obstructedView: 'Pandangan terhalang',
  premiumSeat: 'Kursi premium',
  continueWord: 'Lanjut',
  allFloors: 'Semua level',
  levelsAndAreas: 'Level & area',
  levels: 'Level',
  areas: 'Zona',
  previousSection: 'Bagian sebelumnya',
  nextSection: 'Bagian berikutnya',
  addSeat: 'Tambah kursi',
  added: 'Ditambahkan',
  sectionWord: 'Bagian',
  rowWord: 'Baris',
  seatWord: 'Kursi',
  seeItIn3D: 'Lihat dalam 3D',
  viewFromThisSeat: 'Pandangan dari kursi ini',
  allPrices: 'Semua harga',
  ticketPrices: 'Harga tiket',
  seatCategories: 'Kategori kursi',
  free: 'Gratis',
  yourSeats: 'Kursi Anda',
  ticketType: 'Jenis tiket',
  tierCompanionGuidance: 'Harus bersama tempat kursi roda di sebelahnya',
  findingBestSeats: 'Mencari kursi terbaik…',
  findSeats: 'Cari kursi',
  expandCart: 'Buka panel tiket',
  collapseCart: 'Ciutkan panel tiket',
  continueToCheckout: 'Lanjut ke pembayaran',
  secureMore: 'Amankan lagi',
  selectSeats: 'Pilih kursi',
  pickYourSeats: 'Pilih kursi Anda',
  salesClosedPill: 'Penjualan ditutup',
  salesClosedCta: 'Penjualan ditutup',
  confirmOrCancelSeat: 'Konfirmasi atau batalkan kursi ini',
  securingSeats: 'Mengamankan kursi Anda…',
  openingCheckout: 'Membuka halaman pembayaran aman…',
  testModeExplained:
      'Pesanan di sini bukan pesanan sungguhan dan kartu tidak ditagih',
  displayOptions: 'Opsi tampilan',
  companionSeatsNote: 'Kursi pendamping di sebelahnya tetap bisa dipilih',
  zoomIn: 'Perbesar',
  zoomOut: 'Perkecil',
  rotateVenue: 'Geser untuk memutar venue',
  moveVenue: 'Geser untuk memindahkan venue',
  mapView: 'Denah',
  flat2dMap: 'Denah 2D',
  interactive3dVenueView: 'Tampilan venue 3D interaktif',
  venueView: 'Tampilan venue',
  listView: 'Daftar',
  chooseFromList: 'Pilih kursi dari daftar',
  holdLapsedTitle: 'Kursi Anda sudah dilepas',
  salesClosed: 'Penjualan ditutup',
  salesClosedCopy: 'Penjualan tiket untuk acara ini sudah berakhir.',
  salesClosedToast: 'Penjualan untuk acara ini sudah ditutup.',
  salesNotOpenPill: 'Penjualan belum dibuka',
  salesNotOpenCopy: 'Tiket untuk acara ini belum dijual.',
  salesCloseTitle: 'Penjualan online telah ditutup',
  salesCloseVenue: 'Anda masih bisa membeli tiket di loket tiket tempat acara.',
  salesCloseSwitch:
      'Penjualan online baru saja ditutup. Peta kursi sekarang hanya untuk dilihat.',
  salesCloseTap: 'Kursi tidak bisa dipilih: penjualan online telah ditutup',
  eventEndedTitle: 'Acara ini telah berakhir',
  eventEndedToast: 'Acara ini telah berakhir.',
  soldOutEyebrow: 'Acara ini',
  soldOutTitle: 'Terjual habis',
  soldOutCopy:
      'Saat ini tidak ada kursi bernomor yang tersedia untuk acara ini.',
  holdExpired: 'Waktu tahan habis dan kursi sudah dilepas. Pilih lagi.',
  addingEllipsis: 'Menambahkan…',
  moreTimeAdded: 'Waktu berhasil ditambah. Kursi Anda masih ditahan.',
  couldNotAddMoreTime:
      'Waktu tidak bisa ditambah. Silakan lanjut ke pembayaran sekarang.',
  seatsJustTaken:
      'Satu atau beberapa kursi baru saja diambil. Silakan pilih lagi.',
  ticketTypeSoldOut: 'Jenis tiket tersebut sudah habis. Coba jenis tiket lain.',
  seatsNoLongerAvailableTryAnother:
      'Kursi tersebut sudah tidak tersedia. Coba jumlah lain atau jenis tiket lain.',
  companionPairRequired:
      'Pilih tempat kursi roda di sebelahnya untuk setiap tiket pendamping.',
  ticketOptionNotApplicable:
      'Pilihan tiket tersebut tidak tersedia untuk kursi yang dipilih.',
  maintenancePausedShortly:
      'Pemesanan dihentikan beberapa menit untuk pemeliharaan. Silakan coba lagi sebentar lagi.',
  guestsOnly: 'Acara ini khusus untuk tamu undangan.',
  guestChoiceClosed: 'Pemilihan kursi sedang tidak dibuka.',
  maxOneTicketForOrder: 'Anda bisa memilih maksimal 1 tiket untuk pesanan ini.',
  tooManyAttempts: 'Terlalu banyak percobaan. Tunggu sebentar, lalu coba lagi.',
  seatHeldForRenewal:
      'Salah satu kursi ini dicadangkan untuk pemegang tiket musiman yang masih bisa memperpanjangnya. Pilih kursi lain.',
  seatUnavailable: 'Kursi ini tidak tersedia.',
  eventUnavailable: 'Saat ini tiket tidak bisa dipesan di sini.',
  savedSeatsNotRestored:
      'Kursi pilihan Anda sebelumnya tidak bisa dipulihkan. Silakan pilih lagi.',
  allSetTitle: 'Semua beres',
  confirmedAndOnWay: 'terkonfirmasi. Konfirmasi sedang dikirim.',
  backToMap: 'Kembali ke denah',
  back: 'Kembali',
  mapDidNotLoad: 'Denah kursi gagal dimuat',
  checkConnection: 'Periksa koneksi Anda, lalu coba lagi.',
  offline: 'Anda sedang offline',
  backOnline: 'Kembali online',
  stillHeld: 'Kursi Anda masih ditahan.',
  updating: 'Memperbarui…',
  takingLonger: 'Proses ini lebih lama dari biasanya. Mohon tunggu…',
  loadingTakingLonger:
      'Denah kursi butuh waktu lebih lama untuk dimuat. Mohon tunggu…',
  couldNotReachCheckout: 'Halaman pembayaran tidak dapat dihubungi.',
  accessPausedTitle: 'Kursi ini sedang ditahan',
  accessPausedCopy:
      'Penyelenggara menghentikan sementara pilihan ini. Coba lagi dalam beberapa menit.',
  accessRevokedTitle: 'Tautan akses ini sudah tidak aktif',
  accessRevokedCopy:
      'Minta tautan baru kepada pihak yang mengirimkannya agar Anda bisa lanjut memesan kursi ini.',
  accessUnverifiedTitle: 'Akses Anda tidak dapat diverifikasi',
  accessUnverifiedCopy:
      'Anda tetap bisa memesan kursi yang tampil tersedia. Hubungi pihak yang mengirimkan tautan ini untuk akses ke kursi lainnya.',
  generalAdmission: 'Tanpa nomor kursi',
  numberOfGuests: 'Jumlah tamu',
  chooseGuestsCopy:
      'Pilih jumlah tamu yang akan duduk bersama. Meja ini ditahan khusus untuk rombongan Anda.',
  fewerGuests: 'Kurangi tamu',
  moreGuests: 'Tambah tamu',
  selectTable: 'Pilih meja',
  updateTable: 'Perbarui meja',
  removeWord: 'Hapus',
  floorWord: 'Lantai',
  totalWord: 'Total',
  adjustSelection: 'Ubah pilihan kursi',
  backToSeatMap: 'Kembali ke denah kursi',
  chooseSeats: 'Pilih kursi Anda',
  chooseTickets: 'Pilih tiket',
  placeWord: 'TEMPAT',
  guestsWord: 'Tamu',
  tableWord: 'Meja',
  ticketWord: 'Tiket',
  passport: 'Profil kursi',
  venue3D: '3D',
  venueZone: 'Zona venue',
  venueMapHint:
      'Kursi dipilih dengan kontrol di sekitar denah: jalur harga di atasnya, kontrol bagian di bawahnya, dan panel tiket di bagian paling bawah.',
  previousSeat: 'Kursi sebelumnya',
  nextSeat: 'Kursi berikutnya',
  orbitMode: 'Putar venue',
  panMode: 'Geser venue',
  openInteractive3dVenue: 'Buka venue 3D interaktif',
  showSeatsFor: 'TAMPILKAN KURSI UNTUK',
  accessJumpFirstSection: 'Langsung ke bagian pertama',
  accessJumpNextSection: 'Langsung ke bagian berikutnya',
  fewerTickets: 'Kurangi tiket',
  moreTickets: 'Tambah tiket',
  addTickets: 'Tambahkan tiket',
  noSelectableSeats: 'Saat ini tidak ada kursi yang bisa dipilih.',
  confirmYourTickets: 'Konfirmasi tiket Anda',
  seatsSecuredOpeningCheckout: 'Kursi diamankan. Membuka halaman pembayaran…',
  holdInCheckoutTitle: 'Kursi Anda sudah dalam proses pembayaran',
  holdInCheckoutBody:
      'Selesaikan pembayaran agar kursi tetap milik Anda. Untuk memilih kursi lain, lepas kursi ini dulu — kursi akan dijual kembali.',
  releaseAndChangeSeats: 'Lepas dan ganti kursi',
  holdAlreadyHeldTitle: 'Kursi Anda sudah ditahan',
  holdAlreadyHeldBody: 'Lanjutkan ke pembayaran agar kursi tetap milik Anda.',
  accessExpiredTitle: 'Sesi kursi Anda telah berakhir',
  accessExpiredCopy:
      'Muat ulang denah kursi untuk melanjutkan. Kursi yang sudah ada di keranjang Anda tetap ditahan sampai waktu habis.',
  dismissError: 'Tutup pesan kesalahan',
  testModeLong: 'Mode uji · tidak memesan apa pun',
  seatRemoved: 'Tiket dihapus',
  reloadSeatMap: 'Muat ulang denah kursi',
  seatsTogether: 'Kursi berdampingan',
  moreSeats: 'Tambah kursi',
  fewerSeats: 'Kurangi kursi',
  lookAround: 'Lihat sekeliling',
  aisleSeat: 'Kursi lorong',
  entrance: 'Pintu masuk',
  resale: 'Dijual kembali',
  resaleHolder: 'Pemegang kursi ini menjualnya.',
  howManyTickets: 'Berapa tiket?',
  bookWholeArea: 'Pesan seluruh area',
  bookWord: 'Pesan',
  addTable: 'Tambah meja',
  wholeTable: 'Seluruh meja',
  removeTable: 'Hapus meja',
  changeWord: 'Ubah',
  accessNeeds: <String, String>{
    'wheelchair': 'Tempat kursi roda',
    'companion': 'Kursi pendamping',
    'semi-ambulatory': 'Mobilitas terbatas',
    'designated-aisle': 'Lorong / pindah kursi',
    'step-free': 'Tanpa tangga',
    'hearing': 'Alat bantu dengar',
    'cart': 'Teks langsung',
    'sign-language': 'Bahasa isyarat',
    'low-vision': 'Penglihatan rendah',
    'sensory-friendly': 'Ramah sensorik',
    'plus-size': 'Ukuran besar',
    'lift-armrest': 'Sandaran tangan angkat',
  },
  boothTypes: <String, String>{
    'inline': 'Booth berderet · 1 sisi terbuka',
    'corner': 'Booth sudut · 2 sisi terbuka',
    'peninsula': 'Booth semenanjung · 3 sisi terbuka',
    'island': 'Booth pulau · 4 sisi terbuka',
  },
  seatsLeft: _seatsLeftId,
  moreCount: _moreCountId,
  addMinutes: _addMinutesId,
  fromPrice: _fromPriceId,
  sightline: _sightlineId,
  secureMoreAndCheckout: _secureMoreAndCheckoutId,
  accessFreeCount: _accessFreeCountId,
  seatJustTakenByAnother: _seatJustTakenByAnotherId,
  labelNoLongerAvailable: _labelNoLongerAvailableId,
  labelsNoLongerAvailable: _labelsNoLongerAvailableId,
  couldNotFindSeatsTogether: _couldNotFindSeatsTogetherId,
  maxTicketsForOrder: _maxTicketsForOrderId,
  couldNotRemoveLabel: _couldNotRemoveLabelId,
  peekSecured: _peekSecuredId,
  venueMap: _venueMapId,
  accessibleStep: _accessibleStepId,
  chooseMinMaxGuests: _chooseMinMaxGuestsId,
  chooseMore: _chooseMoreId,
  seatsHeldForNeedMoreTime: _seatsHeldForNeedMoreTimeId,
  accessNeedWithCount: _accessNeedWithCountId,
  rowSeat: _rowSeatId,
  rowSeats: _rowSeatsId,
  placeSeat: _placeSeatId,
  placeSeats: _placeSeatsId,
  seatAlone: _seatAloneId,
  seatsAlone: _seatsAloneId,
  seatRange: _seatRangeId,
  listPair: _listPairId,
  listMiddle: _listMiddleId,
  listLast: _listLastId,
  priceEach: _priceEachId,
  perGuestPrice: _perGuestPriceId,
  addTableFor: _addTableForId,
  atThisTable: _atThisTableId,
  wholeTableNote: _wholeTableNoteId,
  keepGuests: _keepGuestsId,
  changeGuests: _changeGuestsId,
  ticketCount: _ticketCountId,
  findBestSeats: _findBestSeatsId,
  reselectSeats: _reselectSeatsId,
  seatsFree: _seatsFreeId,
  seatsLeftInSection: _seatsLeftInSectionId,
  holdLapsedStillFree: _holdLapsedStillFreeId,
  holdLapsedSomeTaken: _holdLapsedSomeTakenId,
  holdLapsedAllTaken: _holdLapsedAllTakenId,
  accessibleSections: _accessibleSectionsId,
  placesAvailable: _placesAvailableId,
  removeTickets: _removeTicketsId,
  holdMinutesLeft: _holdMinutesLeftId,
  holdSecondsLeft: _holdSecondsLeftId,
  holdLapsedBody: _holdLapsedBodyId,
  seatsNotRecovered: _seatsNotRecoveredId,
  activeFilters: _activeFiltersId,
  accessibilityFiltersActive: _accessibilityFiltersActiveId,
  onlyLeft: _onlyLeftId,
  maintenancePaused: _maintenancePausedId,
  addSeats: _addSeatsId,
  removeSeats: _removeSeatsId,
  soldTogether: _soldTogetherId,
  guestCount: _guestCountId,
  salesCloseHeld: _salesCloseHeldId,
  addTicketsFor: _addTicketsForId,
  continueWithTotal: _continueWithTotalId,
);
