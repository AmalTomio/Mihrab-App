// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malay (`ms`).
class AppLocalizationsMs extends AppLocalizations {
  AppLocalizationsMs([String locale = 'ms']) : super(locale);

  @override
  String get tabPrayer => 'Solat';

  @override
  String get tabNearby => 'Berdekatan';

  @override
  String get tabTracker => 'Penjejak';

  @override
  String get settingsTitle => 'Tetapan';

  @override
  String get settingsPreferences => 'Keutamaan';

  @override
  String get settingsLocation => 'Lokasi';

  @override
  String get locationChoose => 'Pilih';

  @override
  String get settingsLanguage => 'Bahasa';

  @override
  String get languageFooter => 'Seluruh aplikasi menggunakan bahasa ini.';

  @override
  String get settingsTimeFormat => 'Format masa';

  @override
  String get timeFormatSystem => 'Sistem';

  @override
  String get timeFormat12 => '12 jam';

  @override
  String get timeFormat24 => '24 jam';

  @override
  String get timeFormatFooter => 'Sistem mengikut tetapan iPhone anda.';

  @override
  String get settingsAppearance => 'Penampilan';

  @override
  String get appearanceSystem => 'Sistem';

  @override
  String get appearanceLight => 'Cerah';

  @override
  String get appearanceDark => 'Gelap';

  @override
  String get appearanceFooter => 'Sistem mengikut penampilan iPhone anda.';

  @override
  String get appearanceSaveFailed =>
      'Penampilan tidak dapat disimpan. Cuba lagi.';

  @override
  String get appearanceLoadFailed =>
      'Penampilan tidak dapat dimuatkan. Pilih satu tetapan untuk menyimpannya semula.';

  @override
  String get settingsAlerts => 'Makluman dan maklum balas';

  @override
  String get settingsReminders => 'Peringatan solat';

  @override
  String get stateOn => 'Hidup';

  @override
  String get stateOff => 'Mati';

  @override
  String get settingsLiveActivities => 'Live Activities';

  @override
  String get liveActivitiesFooter =>
      'Memaparkan waktu solat seterusnya pada Skrin Kunci dalam sejam terakhir sebelum waktunya.';

  @override
  String get liveActivitiesUnsupported =>
      'Live Activities tidak tersedia pada peranti ini. Ia memerlukan iOS 16.2 atau lebih baharu.';

  @override
  String get liveActivitiesBlocked =>
      'Live Activities dimatikan untuk Mihrab dalam Tetapan iOS. Benarkannya di sana, kemudian kembali ke sini.';

  @override
  String get settingsHaptics => 'Maklum balas haptik';

  @override
  String get settingsAbout => 'Tentang';

  @override
  String aboutVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get aboutSources => 'Sumber data';

  @override
  String get aboutJakim =>
      'Malaysia: jadual rasmi JAKIM, disediakan melalui Waktu Solat.';

  @override
  String get aboutMuis =>
      'Singapura: jadual MUIS melalui data.gov.sg, di bawah Lesen Data Terbuka Singapura.';

  @override
  String get aboutOsm =>
      'Tempat berdekatan: © penyumbang OpenStreetMap, tersedia di bawah ODbL.';

  @override
  String get onboardingSkip => 'Langkau';

  @override
  String get onboardingContinue => 'Teruskan';

  @override
  String get onboardingStart => 'Mulakan';

  @override
  String get welcomeTitle => 'Mihrab';

  @override
  String get welcomeTagline => 'Lebih dekat dengan setiap solat.';

  @override
  String get welcomeBody =>
      'Waktu solat, Kiblat dan penjejak solat anda. Tiada akaun diperlukan.';

  @override
  String get welcomePrivacy =>
      'Jurnal anda kekal pada peranti ini. Tiada analitik dan tiada penjejakan lokasi di latar belakang.';

  @override
  String get onboardingLocationTitle => 'Lokasi anda';

  @override
  String get onboardingLocationBody =>
      'Mihrab membaca lokasi anda ketika aplikasi dibuka sahaja, untuk mencari zon solat anda. Anda juga boleh memilihnya sendiri.';

  @override
  String get onboardingLocationAuto => 'Guna lokasi automatik (disyorkan)';

  @override
  String get onboardingLocationManual => 'Pilih secara manual';

  @override
  String get onboardingLocationWorking => 'Menyemak lokasi…';

  @override
  String onboardingLocationDone(String name) {
    return 'Lokasi solat: $name';
  }

  @override
  String get onboardingLocationDenied =>
      'Akses lokasi tidak dibenarkan, jadi tiada lokasi solat ditetapkan. Pilih satu secara manual untuk melihat waktu solat.';

  @override
  String get onboardingLocationFailed =>
      'Mihrab tidak dapat mengesahkan lokasi anda, jadi tiada lokasi solat ditetapkan. Pilih satu secara manual.';

  @override
  String get onboardingAppearanceTitle => 'Penampilan';

  @override
  String get onboardingAppearanceBody =>
      'Pilih rupa Mihrab. Anda boleh menukarnya kemudian dalam Tetapan.';

  @override
  String get notificationPermissionTitle => 'Benarkan pemberitahuan?';

  @override
  String get notificationPermissionBody =>
      'Mihrab memerlukan kebenaran pemberitahuan untuk mengingatkan anda tentang solat. Hanya peringatan yang anda hidupkan dihantar, dan ia dijadualkan pada peranti ini.';

  @override
  String get notificationPermissionNotNow => 'Bukan sekarang';

  @override
  String get notificationPermissionContinue => 'Teruskan';

  @override
  String get dismiss => 'Tutup';

  @override
  String onboardingStepSemantics(int current, int total, String name) {
    return 'Langkah $current daripada $total, $name';
  }

  @override
  String get stepWelcome => 'Selamat datang';

  @override
  String get stepLocation => 'Lokasi';

  @override
  String get stepAppearance => 'Penampilan';

  @override
  String get onboardingBack => 'Kembali';

  @override
  String get onboardingOpenSettings => 'Buka Tetapan';

  @override
  String get onboardingNotNow => 'Bukan sekarang';

  @override
  String get commonToday => 'Hari ini';

  @override
  String get commonCancel => 'Batal';

  @override
  String get commonDone => 'Selesai';

  @override
  String get commonRetry => 'Cuba lagi';

  @override
  String get commonTryAgain => 'Cuba lagi';

  @override
  String get commonPreviousDay => 'Hari sebelumnya';

  @override
  String get commonNextDay => 'Hari seterusnya';

  @override
  String get prayerFajr => 'Subuh';

  @override
  String get prayerDhuhr => 'Zohor';

  @override
  String get prayerAsr => 'Asar';

  @override
  String get prayerMaghrib => 'Maghrib';

  @override
  String get prayerIsha => 'Isyak';

  @override
  String get prayerImsak => 'Imsak';

  @override
  String get prayerSyuruk => 'Syuruk';

  @override
  String get prayerDhuha => 'Dhuha';

  @override
  String get prayerLoading => 'Memuatkan jadual…';

  @override
  String get prayerChooseLocation => 'Pilih lokasi';

  @override
  String get prayerChooseLocationAction => 'Pilih lokasi';

  @override
  String get prayerUnsupported => 'Jadual waktu solat tidak tersedia di sini';

  @override
  String get prayerScheduleUnavailable => 'Jadual tidak tersedia';

  @override
  String get prayerTomorrow => 'Esok';

  @override
  String get prayerNextUnavailable => 'Waktu solat seterusnya tidak tersedia';

  @override
  String get prayerNoTimetableToday =>
      'Tiada jadual rasmi disimpan untuk hari ini.';

  @override
  String get prayerNextDayMissing => 'Hari rasmi seterusnya belum tersedia.';

  @override
  String get prayerCountdown => 'Kiraan detik';

  @override
  String get prayerCountdownUnavailable => 'tidak tersedia';

  @override
  String get prayerNextHeading => 'Solat seterusnya';

  @override
  String get prayerDailyHeading => 'Solat harian';

  @override
  String get prayerAdditionalTimes => 'Waktu tambahan';

  @override
  String get prayerOpenCalendar => 'Buka kalendar';

  @override
  String get prayerTagNext => 'Seterusnya';

  @override
  String get prayerTagNow => 'Sekarang';

  @override
  String get prayerTimeUnavailable => 'Masa tidak tersedia';

  @override
  String prayerSemanticsNext(String prayer) {
    return '$prayer, solat seterusnya';
  }

  @override
  String prayerSemanticsCurrent(String prayer) {
    return '$prayer, solat semasa';
  }

  @override
  String get prayerNotProvided => 'Tidak disediakan';

  @override
  String get prayerNotProvidedSemantics => 'Tidak disediakan oleh jadual rasmi';

  @override
  String get prayerLastThird => 'Satu pertiga malam terakhir';

  @override
  String get prayerUnavailable => 'Tidak tersedia';

  @override
  String get prayerLastThirdSemantics =>
      'Tidak tersedia, jadual hari berikutnya tiada';

  @override
  String get prayerCalculated => 'Dikira';

  @override
  String get prayerSupplementNote =>
      'Imsak ialah langkah berjaga-jaga dan bukan permulaan puasa. Satu pertiga malam terakhir dikira dari Maghrib hingga Subuh berikutnya.';

  @override
  String prayerSourceSaved(String authority, String date) {
    return '$authority · disimpan $date';
  }

  @override
  String get prayerStale => 'Penyedia menandakan salinan ini sudah lapuk.';

  @override
  String get prayerIncomplete => 'Jadual rasmi tahun ini tidak lengkap.';

  @override
  String get prayerNoTimetableDate =>
      'Tiada jadual rasmi disimpan untuk tarikh ini.';

  @override
  String prayerShowingSaved(String message) {
    return '$message Memaparkan jadual yang disimpan.';
  }

  @override
  String get authorityJakim => 'Jadual rasmi JAKIM';

  @override
  String get authorityMuis => 'Jadual rasmi MUIS';

  @override
  String authorityOther(String authority) {
    return 'Jadual $authority';
  }

  @override
  String get issueNotPublished => 'Jadual rasmi tahun ini belum diterbitkan.';

  @override
  String get issueOffline =>
      'Anda kelihatan tiada sambungan, jadi Mihrab tidak dapat menyemak kemas kini.';

  @override
  String get issueUnavailable =>
      'Perkhidmatan jadual tidak tersedia buat sementara waktu.';

  @override
  String get issueInvalid =>
      'Kemas kini jadual tidak dapat disahkan dan tidak digunakan.';

  @override
  String get issueStorage => 'Jadual tidak dapat disimpan pada peranti ini.';

  @override
  String get hijriYearSuffix => 'H';

  @override
  String get hijriMonth1 => 'Muharam';

  @override
  String get hijriMonth2 => 'Safar';

  @override
  String get hijriMonth3 => 'Rabiulawal';

  @override
  String get hijriMonth4 => 'Rabiulakhir';

  @override
  String get hijriMonth5 => 'Jamadilawal';

  @override
  String get hijriMonth6 => 'Jamadilakhir';

  @override
  String get hijriMonth7 => 'Rejab';

  @override
  String get hijriMonth8 => 'Syaaban';

  @override
  String get hijriMonth9 => 'Ramadan';

  @override
  String get hijriMonth10 => 'Syawal';

  @override
  String get hijriMonth11 => 'Zulkaedah';

  @override
  String get hijriMonth12 => 'Zulhijjah';

  @override
  String get calendarTitle => 'Kalendar';

  @override
  String get calendarEmpty =>
      'Belum ada jadual rasmi disimpan untuk lokasi ini.';

  @override
  String get calendarPreviousMonth => 'Bulan sebelumnya';

  @override
  String get calendarNextMonth => 'Bulan seterusnya';

  @override
  String get calendarDimmedNote =>
      'Hari yang malap tiada jadual rasmi disimpan pada peranti ini.';

  @override
  String get calendarTodaySemantics => 'hari ini';

  @override
  String get calendarNoTimetableSemantics => 'tiada jadual rasmi';

  @override
  String get qiblaTitle => 'Kiblat';

  @override
  String get qiblaDirectionUnavailable => 'Arah tidak tersedia';

  @override
  String get qiblaAllowLocation => 'Benarkan lokasi';

  @override
  String get qiblaGuideOnly =>
      'Sekadar panduan. Sahkan arah dengan masjid tempatan anda jika ragu.';

  @override
  String get qiblaAligned => 'Sejajar';

  @override
  String get qiblaLocating => 'Mencari lokasi anda…';

  @override
  String get qiblaPermissionDenied =>
      'Lokasi dimatikan untuk Mihrab, jadi Kiblat tidak dapat dikira.';

  @override
  String get qiblaPermissionRestricted =>
      'Lokasi disekat. Hidupkannya dalam Tetapan iOS > Privasi & Keselamatan > Perkhidmatan Lokasi > Mihrab.';

  @override
  String get qiblaServicesDisabled =>
      'Perkhidmatan Lokasi dimatikan. Hidupkannya dalam Tetapan iOS.';

  @override
  String get qiblaPositionUnavailable =>
      'Arah Kiblat tidak ditakrifkan atau kedudukan anda tidak tersedia.';

  @override
  String get qiblaApproximate =>
      'Lokasi anda hanya anggaran, jadi arahnya mungkin sedikit tersasar.';

  @override
  String get qiblaNoCompass =>
      'Tiada penderia kompas pada peranti ini, jadi tiada anak panah langsung.';

  @override
  String get qiblaCompassNeedsLocation =>
      'Kompas memerlukan akses lokasi dalam Tetapan iOS.';

  @override
  String get qiblaCompassUnavailable => 'Arah Kiblat tidak tersedia';

  @override
  String qiblaCompassCaption(String caption) {
    return 'Kiblat $caption';
  }

  @override
  String get qiblaCompassAvailable => 'Arah Kiblat tersedia';

  @override
  String get qiblaNoDirection => 'Tiada arah';

  @override
  String get qiblaHeadingInvalid =>
      'Utara sebenar belum tersedia, jadi anak panah langsung dimatikan. Goyangkan telefon anda dalam bentuk angka 8 dan biarkan Lokasi hidup.';

  @override
  String get qiblaOpenSettings => 'Buka Tetapan';

  @override
  String get qiblaMiniNotLive => 'Tidak langsung';

  @override
  String get prayerLayoutGrid => 'Susun atur grid';

  @override
  String get prayerLayoutList => 'Susun atur senarai';

  @override
  String get prayerRemindersTile => 'Peringatan';

  @override
  String prayerRemindersSemantics(String state) {
    return 'Peringatan solat, $state';
  }

  @override
  String get nearbyLocating => 'Mencari lokasi anda';

  @override
  String get nearbySearching => 'Mencari masjid dan surau';

  @override
  String get nearbyEmptyTitle => 'Tiada masjid atau surau ditemui';

  @override
  String get nearbyEmptyBody =>
      'Kami mencari sehingga 25 km. Liputan OpenStreetMap mungkin tidak lengkap, jadi ini tidak bermakna tiada satu pun wujud.';

  @override
  String get nearbySearchAgain => 'Cari semula';

  @override
  String get nearbyIdleTitle => 'Cari masjid dan surau berdekatan anda';

  @override
  String get nearbyIdleBody =>
      'Koordinat semasa anda dihantar sekali ke pelayan Mihrab dan ke OpenStreetMap Overpass untuk mencari tempat. Mihrab tidak menjejaki anda di latar belakang.';

  @override
  String get nearbySearch => 'Cari berdekatan';

  @override
  String get nearbyPermissionDeniedTitle => 'Kebenaran lokasi diperlukan';

  @override
  String get nearbyPermissionDeniedBody =>
      'Benarkan lokasi semasa menggunakan Mihrab untuk mencari masjid berdekatan anda.';

  @override
  String get nearbyForeverTitle => 'Akses lokasi dimatikan';

  @override
  String get nearbyForeverBody =>
      'Hidupkan Lokasi untuk Mihrab dalam Tetapan, kemudian cuba lagi.';

  @override
  String get nearbyServicesTitle => 'Perkhidmatan Lokasi dimatikan';

  @override
  String get nearbyServicesBody =>
      'Hidupkan Perkhidmatan Lokasi dalam Tetapan, kemudian cuba lagi.';

  @override
  String get nearbyTimeoutTitle => 'Lokasi anda tidak dapat diperoleh';

  @override
  String get nearbyTimeoutBody =>
      'Peranti mengambil masa terlalu lama. Cuba lagi di tempat yang lebih terbuka.';

  @override
  String get nearbyUnavailableTitle => 'Lokasi tidak tersedia';

  @override
  String get nearbyUnavailableBody =>
      'Lokasi anda tidak dapat dibaca. Cuba lagi.';

  @override
  String get nearbyOfflineTitle => 'Tidak dapat menghubungi Mihrab';

  @override
  String get nearbyOfflineBody => 'Semak sambungan anda dan cuba lagi.';

  @override
  String get nearbyBusyTitle => 'Carian tidak tersedia buat sementara waktu';

  @override
  String get nearbyBusyBody =>
      'Perkhidmatan data peta sibuk. Tunggu sebentar dan cuba lagi.';

  @override
  String get nearbyInvalidTitle => 'Jawapan pelayan tidak dijangka';

  @override
  String get nearbyInvalidBody =>
      'Pelayan menghantar data yang tidak dapat dibaca Mihrab. Cuba lagi kemudian.';

  @override
  String nearbyCountOne(int count, String radius) {
    return '$count tempat dalam lingkungan $radius';
  }

  @override
  String nearbyCountMany(int count, String radius) {
    return '$count tempat dalam lingkungan $radius';
  }

  @override
  String get nearbyStraightLineNote =>
      'Jarak ialah garis lurus. Laluan tidak tersedia.';

  @override
  String get nearbyCapped => ' Senarai dihadkan; mungkin ada lagi.';

  @override
  String get nearbyApproximate =>
      'Lokasi anggaran dihidupkan, jadi hasil mungkin kurang tepat.';

  @override
  String nearbyAttributionSemantics(String text) {
    return '$text. Membuka halaman hak cipta.';
  }

  @override
  String get nearbyMap => 'Peta';

  @override
  String get nearbyList => 'Senarai';

  @override
  String get nearbyDragResize => 'Seret untuk mengubah saiz hasil';

  @override
  String get nearbyUnnamed => 'Masjid/surau tanpa nama';

  @override
  String nearbyStraightLine(String distance) {
    return '$distance garis lurus';
  }

  @override
  String get nearbyDirections => 'Petunjuk arah';

  @override
  String nearbyDirectionsTo(String name) {
    return 'Petunjuk arah ke $name';
  }

  @override
  String get nearbyOpenDirectionsIn => 'Buka petunjuk arah dalam';

  @override
  String get locationTitle => 'Lokasi solat';

  @override
  String get locationSelected => 'Lokasi dipilih';

  @override
  String get locationAutomatic => 'Lokasi automatik';

  @override
  String get locationAutomaticFooter =>
      'Bagi Malaysia, Mihrab berkongsi koordinat anda dengan Waktu Solat untuk mencari zon solat anda.';

  @override
  String get locationUseAutomatic => 'Guna lokasi automatik';

  @override
  String get locationReplacesManual => 'Menggantikan pilihan manual anda';

  @override
  String get locationChecking => 'Menyemak lokasi…';

  @override
  String get locationRefresh => 'Muat semula lokasi';

  @override
  String get locationChooseManually => 'Pilih secara manual';

  @override
  String get locationMalaysia => 'Malaysia';

  @override
  String get locationPrayerZones => 'Zon solat';

  @override
  String get locationSingapore => 'Singapura';

  @override
  String get locationNational => 'Jadual kebangsaan';

  @override
  String get locationMalaysianZones => 'Zon solat Malaysia';

  @override
  String get locationLoadingZones => 'Memuatkan zon solat';

  @override
  String get locationZonesUnavailable => 'Zon solat tidak tersedia';

  @override
  String get locationCheckConnection => 'Semak sambungan anda dan cuba lagi.';

  @override
  String get locationFindZone => 'Cari zon atau kawasan';

  @override
  String get locationNoMatch => 'Tiada zon sepadan';

  @override
  String get locationMatching => 'Zon sepadan';

  @override
  String get locationUnavailable => 'Lokasi tidak tersedia';

  @override
  String get locationLastKnown => 'Terakhir diketahui';

  @override
  String get locationManual => 'Manual';

  @override
  String get locationChoosePrompt => 'Pilih lokasi';

  @override
  String get locationTimetableUnavailableHere =>
      'Jadual waktu solat tidak tersedia di sini';

  @override
  String get issuePermissionDenied =>
      'Akses lokasi dimatikan. Ketik Muat semula lokasi untuk membenarkannya, atau pilih lokasi solat di bawah.';

  @override
  String get issuePermissionRestricted =>
      'Benarkan lokasi dalam Tetapan iOS, atau pilih lokasi solat di bawah.';

  @override
  String get issueServicesDisabled =>
      'Perkhidmatan Lokasi dimatikan dalam Tetapan iOS.';

  @override
  String get issuePositionUnavailable =>
      'Mihrab tidak dapat menentukan lokasi anda. Cuba lagi atau pilih di bawah.';

  @override
  String get issueAmbiguous =>
      'Mihrab tidak dapat mengesahkan kawasan anda. Hidupkan Lokasi Tepat atau pilih lokasi solat anda di bawah.';

  @override
  String get issueUnsupported =>
      'Jadual rasmi tersedia untuk Malaysia dan Singapura.';

  @override
  String get issueLocationOffline =>
      'Mihrab tidak dapat menghubungi perkhidmatan zon solat. Semak sambungan anda dan cuba lagi.';

  @override
  String get issueProviderUnavailable =>
      'Perkhidmatan zon solat tidak tersedia buat sementara waktu.';

  @override
  String get issueProviderInvalid =>
      'Perkhidmatan zon solat memulangkan hasil yang tidak boleh digunakan.';

  @override
  String get issueLocationStorage =>
      'Mihrab tidak dapat mengakses lokasi solat yang disimpan. Cuba lagi.';

  @override
  String get remindersTitle => 'Peringatan';

  @override
  String get remindersPermissionOff =>
      'Pemberitahuan dimatikan untuk Mihrab, jadi tiada peringatan akan dihantar. Buka Tetapan iOS > Pemberitahuan > Mihrab dan benarkan pemberitahuan.';

  @override
  String get remindersWhen => 'Bila';

  @override
  String get remindersWhenFooter =>
      'Terpakai untuk solat yang dihidupkan di atas. Peringatan dirancang untuk 7 hari akan datang daripada jadual rasmi yang disimpan.';

  @override
  String get remindersAtTime => 'Pada waktu solat';

  @override
  String get remindersBefore => 'Sebelum waktu solat';

  @override
  String get remindersMinutesBefore => 'Minit sebelum';

  @override
  String get remindersSound => 'Mainkan bunyi';

  @override
  String get remindersFriday => 'Jumaat';

  @override
  String get remindersFridayFooter =>
      'Mengingatkan anda 30 minit sebelum Zohor pada hari Jumaat.';

  @override
  String get remindersJumuah => 'Peringatan solat Jumaat';

  @override
  String get remindersRamadan => 'Ramadan';

  @override
  String get remindersRamadanFooter =>
      'Hanya pada hari yang ditandakan kalendar rasmi sebagai Ramadan. Sahur mengingatkan anda 30 minit sebelum Imsak (atau Subuh apabila Imsak tidak diterbitkan); berbuka puasa diingatkan pada waktu Maghrib.';

  @override
  String get remindersSahur => 'Peringatan sahur';

  @override
  String get remindersIftar => 'Peringatan berbuka puasa';

  @override
  String get remindersKeepUpToDate => 'Pastikan waktu sentiasa terkini';

  @override
  String get remindersKeepFooter =>
      'iOS tidak dapat mengemas kini Mihrab ketika ia ditutup. Membuka aplikasi akan memuat turun waktu rasmi terkini dan memperbaharui peringatan anda. Peringatan ini menjemput anda membukanya. Masa penghantaran dan bunyi ditentukan oleh iOS dan tidak dijamin.';

  @override
  String get remindersDaily => 'Peringatan harian untuk membuka Mihrab';

  @override
  String get remindersTime => 'Waktu peringatan';

  @override
  String get remindersWarn => 'Beri amaran sebelum waktu tamat';

  @override
  String notifAtTimeTitle(String prayer) {
    return '$prayer';
  }

  @override
  String notifAtTimeBody(String prayer) {
    return 'Telah masuk waktu $prayer.';
  }

  @override
  String notifBeforeTitle(String prayer) {
    return '$prayer sebentar lagi';
  }

  @override
  String notifBeforeBody(String prayer, int minutes) {
    return '$prayer dalam $minutes minit.';
  }

  @override
  String get notifJumuahTitle => 'Solat Jumaat';

  @override
  String notifJumuahBody(int minutes) {
    return 'Solat Jumaat hampir tiba. Zohor dalam $minutes minit.';
  }

  @override
  String get notifRefreshRequiredTitle => 'Waktu solat perlu dikemas kini';

  @override
  String get notifRefreshRequiredBody =>
      'Buka Mihrab untuk memuat turun waktu solat rasmi terkini dan memperbaharui peringatan anda.';

  @override
  String get notifSahurTitle => 'Sahur hampir tamat';

  @override
  String notifSahurBody(String label, int minutes) {
    return '$label dalam $minutes minit.';
  }

  @override
  String get notifSahurFajrFallback => 'Subuh (Imsak tidak disediakan)';

  @override
  String get notifIftarTitle => 'Berbuka puasa';

  @override
  String get notifIftarBody => 'Telah tiba waktu berbuka puasa (Maghrib).';

  @override
  String get notifDailyRefreshTitle => 'Mihrab';

  @override
  String get notifDailyRefreshBody =>
      'Buka Mihrab untuk mengemas kini waktu solat dan memastikan peringatan anda sentiasa terkini.';

  @override
  String liveAlertTitle(String prayer) {
    return '$prayer dalam 1 jam';
  }

  @override
  String liveStaleLabel(String prayer) {
    return 'Waktu $prayer';
  }

  @override
  String get settingsDeveloper => 'Nyahpepijat';

  @override
  String get journalTitle => 'Penjejak Solat';

  @override
  String get journalSegmentDaily => 'Harian';

  @override
  String get journalSegmentQada => 'Qada';

  @override
  String get journalSegmentFasting => 'Puasa';

  @override
  String get journalSegmentsLabel => 'Bahagian jurnal';

  @override
  String get journalPrivacy =>
      'Peribadi pada peranti ini. Tiada apa-apa dimuat naik.';

  @override
  String get journalDailyHeading => 'Solat';

  @override
  String get journalDailyNote =>
      'Hanya solat yang anda tandakan direkodkan. Solat tanpa rekod tidak dikira sebagai tertinggal.';

  @override
  String get journalRecorded => 'Direkodkan';

  @override
  String get journalNotRecorded => 'Tidak direkodkan';

  @override
  String get journalMarkDone => 'Tandakan selesai';

  @override
  String get journalUndo => 'Buat asal';

  @override
  String get journalRecentHeading => 'Rekod terkini';

  @override
  String get journalRecentEmpty => 'Belum ada rekod.';

  @override
  String journalRecentCount(int count) {
    return '$count daripada 5 direkodkan';
  }

  @override
  String get journalQadaHeading => 'Tertunggak';

  @override
  String get journalQadaNote =>
      'Lejar peribadi anda. Ia berasingan daripada rekod harian dan tiada apa-apa ditambah secara automatik.';

  @override
  String get journalQadaSelect => 'Pilih satu solat, kemudian kuantiti.';

  @override
  String get journalQadaOwed => 'Tambah tertunggak';

  @override
  String get journalQadaCompleted => 'Rekod diganti';

  @override
  String get journalQadaQuantity => 'Kuantiti';

  @override
  String get journalQadaHistory => 'Sejarah';

  @override
  String get journalQadaHistoryEmpty => 'Belum ada catatan.';

  @override
  String get journalQadaReverse => 'Batalkan';

  @override
  String get journalQadaReversed => 'Dibatalkan';

  @override
  String get journalQadaReversal => 'Pembatalan';

  @override
  String get journalQadaReverseTitle => 'Batalkan catatan ini?';

  @override
  String get journalQadaReverseBody =>
      'Satu baris pembatalan akan membatalkan catatan ini. Ia hanya boleh dilakukan sekali dan tidak boleh diundurkan.';

  @override
  String get journalKindOwed => 'Tertunggak';

  @override
  String get journalKindCompleted => 'Diganti';

  @override
  String get journalQuantityDecrease => 'Kurangkan kuantiti';

  @override
  String get journalQuantityIncrease => 'Tambah kuantiti';

  @override
  String journalOutstandingSemantics(String prayer, int count) {
    return '$prayer, $count tertunggak';
  }

  @override
  String get journalErrNotFound => 'Catatan tidak ditemui.';

  @override
  String get journalErrReversalReverse => 'Pembatalan tidak boleh dibatalkan.';

  @override
  String get journalErrAlreadyReversed => 'Catatan ini sudah dibatalkan.';

  @override
  String get journalErrGeneric => 'Sesuatu tidak kena. Sila cuba lagi.';

  @override
  String journalErrQuantity(String max) {
    return 'Masukkan kuantiti antara 1 dan $max.';
  }

  @override
  String get journalErrNegative =>
      'Itu akan menjadikan jumlah tertunggak negatif.';

  @override
  String get journalFastingHeading => 'Rekod puasa';

  @override
  String get journalFastingNote =>
      'Pilih apa yang anda lakukan pada tarikh ini. Mihrab tidak menentukan sama ada puasa diwajibkan.';

  @override
  String get journalStatusUnrecorded => 'Tidak direkodkan';

  @override
  String get journalStatusCompleted => 'Berpuasa';

  @override
  String get journalStatusNotFasted => 'Tidak berpuasa';

  @override
  String get journalStatusExempted => 'Dikecualikan';

  @override
  String get journalFastingHistory => 'Sejarah puasa';

  @override
  String get journalFastingHistoryEmpty => 'Belum ada rekod puasa.';

  @override
  String journalHijriOfficial(String date, String source) {
    return 'Tarikh Hijrah rasmi: $date ($source)';
  }

  @override
  String get journalHijriNone => 'Tiada tarikh Hijrah rasmi untuk hari ini.';

  @override
  String get journalRamadanNoTimetable =>
      'Pilih lokasi untuk melihat tarikh Hijrah rasmi. Anda masih boleh merekod puasa mengikut tarikh.';

  @override
  String get journalRamadanUnavailable =>
      'Kalendar Hijrah rasmi tidak tersedia untuk kawasan ini, jadi Mihrab tidak dapat menentukan bila Ramadan bermula. Anda masih boleh merekod puasa mengikut tarikh Masihi.';

  @override
  String get journalRamadanNone =>
      'Jadual rasmi yang disimpan tiada tarikh Ramadan.';

  @override
  String journalRamadanToday(int day, String date) {
    return 'Ramadan, hari ke-$day (rasmi $date)';
  }

  @override
  String journalRamadanUpcoming(String first, String last, int count) {
    return 'Tarikh Ramadan rasmi dalam jadual anda yang disimpan: $first hingga $last ($count hari).';
  }

  @override
  String get journalSahurImsak => 'Sahur tamat (Imsak)';

  @override
  String get journalSahurFajr => 'Sahur tamat (Subuh, Imsak tidak disediakan)';

  @override
  String get journalIftar => 'Berbuka puasa (Maghrib)';

  @override
  String get countdownLessThanMinute => 'kurang daripada seminit';

  @override
  String countdownHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jam',
    );
    return '$_temp0';
  }

  @override
  String countdownMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minit',
    );
    return '$_temp0';
  }

  @override
  String get hijriCalculatedMarker => 'Kiraan';

  @override
  String hijriCalculatedSemantics(String date) {
    return '$date, dikira oleh AlAdhan (Umm al-Qura), mungkin berbeza daripada tarikh rasmi';
  }

  @override
  String hijriOfficialSemantics(String date) {
    return '$date, rasmi';
  }

  @override
  String get calendarHijriNote =>
      'Nombor kecil ialah hari Hijrah. Tanda ≈ bermaksud dikira oleh AlAdhan (Umm al-Qura), yang mungkin berbeza daripada tarikh rasmi.';

  @override
  String get headerHijriUnavailable => 'Tarikh Hijrah tidak tersedia';

  @override
  String headerHijriUnavailableSource(String source) {
    return 'Tarikh Hijrah tidak tersedia ($source)';
  }

  @override
  String headerSavedChip(String date) {
    return 'Disimpan $date';
  }

  @override
  String get locationAuto => 'Auto';

  @override
  String get locationNationalShort => 'Kebangsaan';

  @override
  String prayerRakaat(int count) {
    return '$count rakaat';
  }

  @override
  String get settingsGeneral => 'Umum';

  @override
  String get settingsPrayerAlerts => 'Solat & Amaran';

  @override
  String get settingsTools => 'Alat';

  @override
  String get settingsToolsQibla => 'Kompas Kiblat';

  @override
  String get journalQadaTotal => 'Jumlah tertunggak';

  @override
  String get journalQadaTotalNone => 'Tiada yang tertunggak';

  @override
  String journalQadaTotalSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count solat untuk diganti',
      one: '1 solat untuk diganti',
    );
    return '$_temp0';
  }

  @override
  String get journalFastingToday => 'Rekod puasa';

  @override
  String get journalRamadanHeading => 'Ramadan';

  @override
  String get journalDailySummaryHint =>
      'Ketik solat di bawah untuk merekodkannya.';

  @override
  String get debugSystemStatus => 'Status Sistem';

  @override
  String get debugBackend => 'Bahagian belakang';

  @override
  String get debugDatabase => 'Pangkalan data';

  @override
  String get debugOnline => 'Dalam talian';

  @override
  String get debugConnected => 'Disambungkan';

  @override
  String get debugUnavailable => 'Tidak tersedia';

  @override
  String get debugRefreshStatus => 'Muat semula status';

  @override
  String get debugRefreshing => 'Memuat semula…';

  @override
  String get debugTryAgain => 'Cuba lagi';

  @override
  String get debugCheckFailed =>
      'Tidak dapat melengkapkan semakan bahagian belakang.';

  @override
  String get debugChecking => 'Menyemak status bahagian belakang';

  @override
  String get qiblaTurnRight => 'Pusing ke kanan';

  @override
  String get qiblaTurnLeft => 'Pusing ke kiri';

  @override
  String get qiblaCalibrate => 'Tentukur kompas';

  @override
  String get qiblaHeadingUnavailable => 'Arah kompas tidak tersedia';

  @override
  String get qiblaNorthUpPreview => 'Paparan arah utara';

  @override
  String get qiblaMiniCalibrate => 'Tentukur';

  @override
  String get qiblaCompassAligned => 'Kiblat sejajar';

  @override
  String get qiblaAccuracyGood => 'Ketepatan kompas: baik';

  @override
  String get qiblaAccuracyFair =>
      'Ketepatan kompas: sederhana. Goyangkan telefon anda dalam bentuk angka 8 untuk menentukur.';

  @override
  String get qiblaAccuracyPoor =>
      'Ketepatan kompas: rendah. Jauhi logam, magnet dan peralatan elektronik, kemudian goyangkan telefon anda dalam bentuk angka 8. Penyejajaran dijeda.';

  @override
  String journalDailyProgress(int count) {
    return '$count daripada 5 ditunaikan';
  }

  @override
  String get journalStatusPrayed => 'Ditunaikan';

  @override
  String get journalUndoTitle => 'Buang rekod ini?';

  @override
  String journalUndoBody(String prayer) {
    return '$prayer akan kembali menjadi tidak direkodkan.';
  }

  @override
  String get journalUndoConfirm => 'Buang rekod';

  @override
  String get journalMarkPrayedHint =>
      'Ketik dua kali untuk menandakan sebagai ditunaikan';

  @override
  String get journalUndoHint => 'Ketik dua kali untuk membuang rekod ini';

  @override
  String journalFastingSummary(int fasted, int notFasted, int exempted) {
    return 'Berpuasa $fasted · Tidak berpuasa $notFasted · Dikecualikan $exempted';
  }

  @override
  String get journalQadaActionsHeading => 'Tambah atau rekod';
}
