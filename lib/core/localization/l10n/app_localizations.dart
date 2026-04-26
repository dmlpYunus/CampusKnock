import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('tr'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In tr, this message translates to:
  /// **'CampusKnock'**
  String get appName;

  /// No description provided for @login.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get login;

  /// No description provided for @logout.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış Yap'**
  String get logout;

  /// No description provided for @register.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt Ol'**
  String get register;

  /// No description provided for @email.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get email;

  /// No description provided for @password.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre Tekrar'**
  String get confirmPassword;

  /// No description provided for @forgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi Unuttum'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi Sıfırla'**
  String get resetPassword;

  /// No description provided for @sendResetEmail.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlama E-postası Gönder'**
  String get sendResetEmail;

  /// No description provided for @resetPasswordHint.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresinizi girin, şifre yenileme bağlantısı gönderilecektir.'**
  String get resetPasswordHint;

  /// No description provided for @emailSent.
  ///
  /// In tr, this message translates to:
  /// **'E-posta Gönderildi'**
  String get emailSent;

  /// No description provided for @emailSentMessage.
  ///
  /// In tr, this message translates to:
  /// **'Şifre sıfırlama bağlantısı e-posta adresinize gönderildi.'**
  String get emailSentMessage;

  /// No description provided for @resendEmail.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Gönder'**
  String get resendEmail;

  /// No description provided for @backToLogin.
  ///
  /// In tr, this message translates to:
  /// **'Girişe Dön'**
  String get backToLogin;

  /// No description provided for @firstName.
  ///
  /// In tr, this message translates to:
  /// **'Ad'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In tr, this message translates to:
  /// **'Soyad'**
  String get lastName;

  /// No description provided for @studentNumber.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci Numarası'**
  String get studentNumber;

  /// No description provided for @department.
  ///
  /// In tr, this message translates to:
  /// **'Bölüm'**
  String get department;

  /// No description provided for @selectDepartment.
  ///
  /// In tr, this message translates to:
  /// **'Bölüm Seçin'**
  String get selectDepartment;

  /// No description provided for @changePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifre Değiştir'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut Şifre'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Şifre'**
  String get newPassword;

  /// No description provided for @save.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @confirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get confirm;

  /// No description provided for @yes.
  ///
  /// In tr, this message translates to:
  /// **'Evet'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In tr, this message translates to:
  /// **'Hayır'**
  String get no;

  /// No description provided for @loading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In tr, this message translates to:
  /// **'Hata'**
  String get error;

  /// No description provided for @success.
  ///
  /// In tr, this message translates to:
  /// **'Başarılı'**
  String get success;

  /// No description provided for @retry.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get retry;

  /// No description provided for @noData.
  ///
  /// In tr, this message translates to:
  /// **'Veri bulunamadı'**
  String get noData;

  /// No description provided for @noSearchResults.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı'**
  String get noSearchResults;

  /// No description provided for @home.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get home;

  /// No description provided for @appointments.
  ///
  /// In tr, this message translates to:
  /// **'Randevular'**
  String get appointments;

  /// No description provided for @notifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @settings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In tr, this message translates to:
  /// **'Tema'**
  String get theme;

  /// No description provided for @themeSystem.
  ///
  /// In tr, this message translates to:
  /// **'Sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In tr, this message translates to:
  /// **'Açık'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In tr, this message translates to:
  /// **'Koyu'**
  String get themeDark;

  /// No description provided for @upcomingAppointments.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan Randevular'**
  String get upcomingAppointments;

  /// No description provided for @pastAppointments.
  ///
  /// In tr, this message translates to:
  /// **'Randevu Geçmişi'**
  String get pastAppointments;

  /// No description provided for @newAppointment.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Randevu'**
  String get newAppointment;

  /// No description provided for @appointmentDetail.
  ///
  /// In tr, this message translates to:
  /// **'Randevu Detayı'**
  String get appointmentDetail;

  /// No description provided for @appointmentStatus.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get appointmentStatus;

  /// No description provided for @appointmentDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih'**
  String get appointmentDate;

  /// No description provided for @appointmentTime.
  ///
  /// In tr, this message translates to:
  /// **'Saat'**
  String get appointmentTime;

  /// No description provided for @appointmentTopic.
  ///
  /// In tr, this message translates to:
  /// **'Konu'**
  String get appointmentTopic;

  /// No description provided for @appointmentInstructor.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlisi'**
  String get appointmentInstructor;

  /// No description provided for @appointmentStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci'**
  String get appointmentStudent;

  /// No description provided for @pending.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get pending;

  /// No description provided for @approved.
  ///
  /// In tr, this message translates to:
  /// **'Onaylandı'**
  String get approved;

  /// No description provided for @rejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedildi'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edildi'**
  String get cancelled;

  /// No description provided for @expired.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtsız'**
  String get expired;

  /// No description provided for @completed.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get completed;

  /// No description provided for @missed.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtsız'**
  String get missed;

  /// No description provided for @filterAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get filterAll;

  /// No description provided for @filterCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan'**
  String get filterCompleted;

  /// No description provided for @filterMissed.
  ///
  /// In tr, this message translates to:
  /// **'Yanıtsız'**
  String get filterMissed;

  /// No description provided for @filterRejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedilen'**
  String get filterRejected;

  /// No description provided for @filterCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edilen'**
  String get filterCancelled;

  /// No description provided for @approveAppointment.
  ///
  /// In tr, this message translates to:
  /// **'Randevuyu Onayla'**
  String get approveAppointment;

  /// No description provided for @rejectAppointment.
  ///
  /// In tr, this message translates to:
  /// **'Randevuyu Reddet'**
  String get rejectAppointment;

  /// No description provided for @cancelAppointment.
  ///
  /// In tr, this message translates to:
  /// **'Randevuyu İptal Et'**
  String get cancelAppointment;

  /// No description provided for @rejectionReason.
  ///
  /// In tr, this message translates to:
  /// **'Red Sebebi'**
  String get rejectionReason;

  /// No description provided for @cancellationReason.
  ///
  /// In tr, this message translates to:
  /// **'İptal Sebebi'**
  String get cancellationReason;

  /// No description provided for @additionalNote.
  ///
  /// In tr, this message translates to:
  /// **'Ek Not (Opsiyonel)'**
  String get additionalNote;

  /// No description provided for @zoomLink.
  ///
  /// In tr, this message translates to:
  /// **'Zoom Linki'**
  String get zoomLink;

  /// No description provided for @joinMeeting.
  ///
  /// In tr, this message translates to:
  /// **'Toplantıya Katıl'**
  String get joinMeeting;

  /// No description provided for @myAvailability.
  ///
  /// In tr, this message translates to:
  /// **'Müsait Saatler'**
  String get myAvailability;

  /// No description provided for @workingHours.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma Saatleri'**
  String get workingHours;

  /// No description provided for @blockedDates.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı Günler'**
  String get blockedDates;

  /// No description provided for @addBlockedDate.
  ///
  /// In tr, this message translates to:
  /// **'Gün Kapat'**
  String get addBlockedDate;

  /// No description provided for @weeklySchedule.
  ///
  /// In tr, this message translates to:
  /// **'Haftalık Program'**
  String get weeklySchedule;

  /// No description provided for @monday.
  ///
  /// In tr, this message translates to:
  /// **'Pazartesi'**
  String get monday;

  /// No description provided for @tuesday.
  ///
  /// In tr, this message translates to:
  /// **'Salı'**
  String get tuesday;

  /// No description provided for @wednesday.
  ///
  /// In tr, this message translates to:
  /// **'Çarşamba'**
  String get wednesday;

  /// No description provided for @thursday.
  ///
  /// In tr, this message translates to:
  /// **'Perşembe'**
  String get thursday;

  /// No description provided for @friday.
  ///
  /// In tr, this message translates to:
  /// **'Cuma'**
  String get friday;

  /// No description provided for @saturday.
  ///
  /// In tr, this message translates to:
  /// **'Cumartesi'**
  String get saturday;

  /// No description provided for @sunday.
  ///
  /// In tr, this message translates to:
  /// **'Pazar'**
  String get sunday;

  /// No description provided for @reminderSettings.
  ///
  /// In tr, this message translates to:
  /// **'Hatırlatıcı Ayarları'**
  String get reminderSettings;

  /// No description provided for @reminderBefore.
  ///
  /// In tr, this message translates to:
  /// **'Randevudan kaç dakika önce hatırlat'**
  String get reminderBefore;

  /// No description provided for @instructors.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlileri'**
  String get instructors;

  /// No description provided for @students.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenciler'**
  String get students;

  /// No description provided for @departments.
  ///
  /// In tr, this message translates to:
  /// **'Bölümler'**
  String get departments;

  /// No description provided for @addInstructor.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlisi Ekle'**
  String get addInstructor;

  /// No description provided for @addDepartment.
  ///
  /// In tr, this message translates to:
  /// **'Bölüm Ekle'**
  String get addDepartment;

  /// No description provided for @addRejectionReason.
  ///
  /// In tr, this message translates to:
  /// **'Red/İptal Sebebi Ekle'**
  String get addRejectionReason;

  /// No description provided for @rejectionReasons.
  ///
  /// In tr, this message translates to:
  /// **'Red/İptal Sebepleri'**
  String get rejectionReasons;

  /// No description provided for @systemSettings.
  ///
  /// In tr, this message translates to:
  /// **'Sistem Ayarları'**
  String get systemSettings;

  /// No description provided for @maxActiveAppointments.
  ///
  /// In tr, this message translates to:
  /// **'Maks. Aktif Randevu'**
  String get maxActiveAppointments;

  /// No description provided for @responseDeadlineHours.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt Süresi (Saat)'**
  String get responseDeadlineHours;

  /// No description provided for @statistics.
  ///
  /// In tr, this message translates to:
  /// **'İstatistikler'**
  String get statistics;

  /// No description provided for @totalStudents.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Öğrenci'**
  String get totalStudents;

  /// No description provided for @totalInstructors.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Öğretim Görevlisi'**
  String get totalInstructors;

  /// No description provided for @totalAppointments.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Randevu'**
  String get totalAppointments;

  /// No description provided for @noUpcomingAppointments.
  ///
  /// In tr, this message translates to:
  /// **'Yaklaşan randevu bulunmuyor'**
  String get noUpcomingAppointments;

  /// No description provided for @noPastAppointments.
  ///
  /// In tr, this message translates to:
  /// **'Randevu geçmişi bulunmuyor'**
  String get noPastAppointments;

  /// No description provided for @noNotifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim bulunmuyor'**
  String get noNotifications;

  /// No description provided for @markAllRead.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Okundu İşaretle'**
  String get markAllRead;

  /// No description provided for @deactivateAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı Devre Dışı Bırak'**
  String get deactivateAccount;

  /// No description provided for @activateAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabı Etkinleştir'**
  String get activateAccount;

  /// No description provided for @accountDeactivated.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınız devre dışı bırakılmıştır.'**
  String get accountDeactivated;

  /// No description provided for @title.
  ///
  /// In tr, this message translates to:
  /// **'Unvan'**
  String get title;

  /// No description provided for @selectTitle.
  ///
  /// In tr, this message translates to:
  /// **'Unvan Seçin'**
  String get selectTitle;

  /// No description provided for @dr.
  ///
  /// In tr, this message translates to:
  /// **'Dr.'**
  String get dr;

  /// No description provided for @prof.
  ///
  /// In tr, this message translates to:
  /// **'Prof. Dr.'**
  String get prof;

  /// No description provided for @assocProf.
  ///
  /// In tr, this message translates to:
  /// **'Doç. Dr.'**
  String get assocProf;

  /// No description provided for @assistProf.
  ///
  /// In tr, this message translates to:
  /// **'Dr. Öğr. Üyesi'**
  String get assistProf;

  /// No description provided for @lecturer.
  ///
  /// In tr, this message translates to:
  /// **'Öğr. Gör.'**
  String get lecturer;

  /// No description provided for @researchAssistant.
  ///
  /// In tr, this message translates to:
  /// **'Arş. Gör.'**
  String get researchAssistant;

  /// No description provided for @adminPanel.
  ///
  /// In tr, this message translates to:
  /// **'CampusKnock Admin'**
  String get adminPanel;

  /// No description provided for @dashboard.
  ///
  /// In tr, this message translates to:
  /// **'Gösterge Paneli'**
  String get dashboard;

  /// No description provided for @search.
  ///
  /// In tr, this message translates to:
  /// **'Ara'**
  String get search;

  /// No description provided for @edit.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get edit;

  /// No description provided for @activate.
  ///
  /// In tr, this message translates to:
  /// **'Etkinleştir'**
  String get activate;

  /// No description provided for @deactivate.
  ///
  /// In tr, this message translates to:
  /// **'Devre Dışı Bırak'**
  String get deactivate;

  /// No description provided for @confirmAction.
  ///
  /// In tr, this message translates to:
  /// **'İşlemi Onayla'**
  String get confirmAction;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @actions.
  ///
  /// In tr, this message translates to:
  /// **'İşlemler'**
  String get actions;

  /// No description provided for @active.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get active;

  /// No description provided for @inactive.
  ///
  /// In tr, this message translates to:
  /// **'Pasif'**
  String get inactive;

  /// No description provided for @filter.
  ///
  /// In tr, this message translates to:
  /// **'Filtrele'**
  String get filter;

  /// No description provided for @clearFilter.
  ///
  /// In tr, this message translates to:
  /// **'Filtreyi Temizle'**
  String get clearFilter;

  /// No description provided for @required.
  ///
  /// In tr, this message translates to:
  /// **'Zorunlu'**
  String get required;

  /// No description provided for @refresh.
  ///
  /// In tr, this message translates to:
  /// **'Yenile'**
  String get refresh;

  /// No description provided for @details.
  ///
  /// In tr, this message translates to:
  /// **'Detaylar'**
  String get details;

  /// No description provided for @add.
  ///
  /// In tr, this message translates to:
  /// **'Ekle'**
  String get add;

  /// No description provided for @statusBreakdown.
  ///
  /// In tr, this message translates to:
  /// **'Durum Dağılımı'**
  String get statusBreakdown;

  /// No description provided for @thisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay'**
  String get thisMonth;

  /// No description provided for @lastMonth.
  ///
  /// In tr, this message translates to:
  /// **'Geçen Ay'**
  String get lastMonth;

  /// No description provided for @monthlyChange.
  ///
  /// In tr, this message translates to:
  /// **'Aylık Değişim'**
  String get monthlyChange;

  /// No description provided for @pendingCount.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get pendingCount;

  /// No description provided for @approvedCount.
  ///
  /// In tr, this message translates to:
  /// **'Onaylandı'**
  String get approvedCount;

  /// No description provided for @rejectedCount.
  ///
  /// In tr, this message translates to:
  /// **'Reddedildi'**
  String get rejectedCount;

  /// No description provided for @cancelledCount.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edildi'**
  String get cancelledCount;

  /// No description provided for @appointmentsThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Randevu (Bu Ay)'**
  String get appointmentsThisMonth;

  /// No description provided for @appointmentsLastMonth.
  ///
  /// In tr, this message translates to:
  /// **'Geçen Ay Randevular'**
  String get appointmentsLastMonth;

  /// No description provided for @totalActive.
  ///
  /// In tr, this message translates to:
  /// **'Toplam Aktif'**
  String get totalActive;

  /// No description provided for @createdToday.
  ///
  /// In tr, this message translates to:
  /// **'Bugün Oluşturulan'**
  String get createdToday;

  /// No description provided for @newStudentsThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Yeni Öğrenci'**
  String get newStudentsThisMonth;

  /// No description provided for @newInstructorsThisMonth.
  ///
  /// In tr, this message translates to:
  /// **'Bu Ay Yeni Öğretim Görevlisi'**
  String get newInstructorsThisMonth;

  /// No description provided for @allStatuses.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Durumlar'**
  String get allStatuses;

  /// No description provided for @dateRange.
  ///
  /// In tr, this message translates to:
  /// **'Tarih Aralığı'**
  String get dateRange;

  /// No description provided for @startDate.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç Tarihi'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş Tarihi'**
  String get endDate;

  /// No description provided for @appointmentDetails.
  ///
  /// In tr, this message translates to:
  /// **'Randevu Detayları'**
  String get appointmentDetails;

  /// No description provided for @deleteAppointment.
  ///
  /// In tr, this message translates to:
  /// **'Randevuyu Sil'**
  String get deleteAppointment;

  /// No description provided for @deleteAppointmentConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu randevuyu silmek istediğinize emin misiniz? Bu işlem geri alınamaz.'**
  String get deleteAppointmentConfirm;

  /// No description provided for @createOnBehalf.
  ///
  /// In tr, this message translates to:
  /// **'Adına Oluştur'**
  String get createOnBehalf;

  /// No description provided for @selectStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci Seçin'**
  String get selectStudent;

  /// No description provided for @selectInstructor.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlisi Seçin'**
  String get selectInstructor;

  /// No description provided for @selectDate.
  ///
  /// In tr, this message translates to:
  /// **'Tarih Seçin'**
  String get selectDate;

  /// No description provided for @selectTime.
  ///
  /// In tr, this message translates to:
  /// **'Saat Seçin'**
  String get selectTime;

  /// No description provided for @adminOverride.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici Geçersiz Kılma'**
  String get adminOverride;

  /// No description provided for @bypassLimitWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem, öğretim görevlisinin randevu limitini aşacaktır.'**
  String get bypassLimitWarning;

  /// No description provided for @noAppointmentsFound.
  ///
  /// In tr, this message translates to:
  /// **'Randevu bulunamadı'**
  String get noAppointmentsFound;

  /// No description provided for @adminCreatedAppointment.
  ///
  /// In tr, this message translates to:
  /// **'Yönetici Tarafından Oluşturulan Randevu'**
  String get adminCreatedAppointment;

  /// No description provided for @searchStudents.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci Ara'**
  String get searchStudents;

  /// No description provided for @searchByName.
  ///
  /// In tr, this message translates to:
  /// **'İsme Göre Ara'**
  String get searchByName;

  /// No description provided for @searchByStudentNumber.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci Numarasına Göre Ara'**
  String get searchByStudentNumber;

  /// No description provided for @searchByDepartment.
  ///
  /// In tr, this message translates to:
  /// **'Bölüme Göre Ara'**
  String get searchByDepartment;

  /// No description provided for @searchByUuid.
  ///
  /// In tr, this message translates to:
  /// **'UUID ile Ara'**
  String get searchByUuid;

  /// No description provided for @editStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenciyi Düzenle'**
  String get editStudent;

  /// No description provided for @studentDetail.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci Detayı'**
  String get studentDetail;

  /// No description provided for @studentNumberExists.
  ///
  /// In tr, this message translates to:
  /// **'Bu öğrenci numarası zaten mevcut'**
  String get studentNumberExists;

  /// No description provided for @updateStudent.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenciyi Güncelle'**
  String get updateStudent;

  /// No description provided for @studentUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci başarıyla güncellendi'**
  String get studentUpdated;

  /// No description provided for @noStudentsFound.
  ///
  /// In tr, this message translates to:
  /// **'Öğrenci bulunamadı'**
  String get noStudentsFound;

  /// No description provided for @studentNumberLabel.
  ///
  /// In tr, this message translates to:
  /// **'No: {number}'**
  String studentNumberLabel(String number);

  /// No description provided for @deptLabel.
  ///
  /// In tr, this message translates to:
  /// **'Bölüm: {dept}'**
  String deptLabel(String dept);

  /// No description provided for @searchInstructors.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlisi Ara'**
  String get searchInstructors;

  /// No description provided for @editInstructor.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlisini Düzenle'**
  String get editInstructor;

  /// No description provided for @deleteInstructor.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlisini Sil'**
  String get deleteInstructor;

  /// No description provided for @deleteInstructorConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu öğretim görevlisini silmek istediğinize emin misiniz? Bu işlem geri alınamaz.'**
  String get deleteInstructorConfirm;

  /// No description provided for @instructorDeleted.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim görevlisi silindi'**
  String get instructorDeleted;

  /// No description provided for @instructorUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim görevlisi güncellendi'**
  String get instructorUpdated;

  /// No description provided for @instructorAddedSuccess.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim görevlisi başarıyla eklendi'**
  String get instructorAddedSuccess;

  /// No description provided for @noInstructorsFound.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim görevlisi bulunamadı'**
  String get noInstructorsFound;

  /// No description provided for @bulkImport.
  ///
  /// In tr, this message translates to:
  /// **'Toplu İçe Aktar'**
  String get bulkImport;

  /// No description provided for @importCsv.
  ///
  /// In tr, this message translates to:
  /// **'CSV İçe Aktar'**
  String get importCsv;

  /// No description provided for @importProgress.
  ///
  /// In tr, this message translates to:
  /// **'İçe Aktarma Durumu'**
  String get importProgress;

  /// No description provided for @importSuccess.
  ///
  /// In tr, this message translates to:
  /// **'İçe Aktarma Başarılı'**
  String get importSuccess;

  /// No description provided for @importErrors.
  ///
  /// In tr, this message translates to:
  /// **'İçe Aktarma Hataları'**
  String get importErrors;

  /// No description provided for @selectCsvFile.
  ///
  /// In tr, this message translates to:
  /// **'CSV Dosyası Seçin'**
  String get selectCsvFile;

  /// No description provided for @csvFormat.
  ///
  /// In tr, this message translates to:
  /// **'CSV Formatı'**
  String get csvFormat;

  /// No description provided for @temporaryPassword.
  ///
  /// In tr, this message translates to:
  /// **'Geçici Şifre'**
  String get temporaryPassword;

  /// No description provided for @couldNotLoadDepartments.
  ///
  /// In tr, this message translates to:
  /// **'Bölümler yüklenemedi'**
  String get couldNotLoadDepartments;

  /// No description provided for @pleaseSelectDepartment.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen bir bölüm seçin'**
  String get pleaseSelectDepartment;

  /// No description provided for @invalidEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz e-posta'**
  String get invalidEmail;

  /// No description provided for @minChars.
  ///
  /// In tr, this message translates to:
  /// **'En az {count} karakter'**
  String minChars(int count);

  /// No description provided for @mustContainUppercase.
  ///
  /// In tr, this message translates to:
  /// **'Büyük harf içermeli'**
  String get mustContainUppercase;

  /// No description provided for @mustContainDigit.
  ///
  /// In tr, this message translates to:
  /// **'Rakam içermeli'**
  String get mustContainDigit;

  /// No description provided for @editDepartment.
  ///
  /// In tr, this message translates to:
  /// **'Bölümü Düzenle'**
  String get editDepartment;

  /// No description provided for @deleteDepartment.
  ///
  /// In tr, this message translates to:
  /// **'Bölümü Sil'**
  String get deleteDepartment;

  /// No description provided for @deleteDepartmentConfirm.
  ///
  /// In tr, this message translates to:
  /// **'\"{name}\" silinsin mi?\n\nBu işlem geri alınamaz.'**
  String deleteDepartmentConfirm(String name);

  /// No description provided for @departmentNameTr.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe Ad'**
  String get departmentNameTr;

  /// No description provided for @departmentNameEn.
  ///
  /// In tr, this message translates to:
  /// **'İngilizce Ad'**
  String get departmentNameEn;

  /// No description provided for @addReason.
  ///
  /// In tr, this message translates to:
  /// **'Sebep Ekle'**
  String get addReason;

  /// No description provided for @deleteReason.
  ///
  /// In tr, this message translates to:
  /// **'Sebebi Sil'**
  String get deleteReason;

  /// No description provided for @settingsSaved.
  ///
  /// In tr, this message translates to:
  /// **'Ayarlar kaydedildi'**
  String get settingsSaved;

  /// No description provided for @saveSettings.
  ///
  /// In tr, this message translates to:
  /// **'Ayarları Kaydet'**
  String get saveSettings;

  /// No description provided for @maxActiveAppointmentsPerInstructor.
  ///
  /// In tr, this message translates to:
  /// **'Öğretim Görevlisi Başına Maks. Aktif Randevu'**
  String get maxActiveAppointmentsPerInstructor;

  /// No description provided for @responseDeadline.
  ///
  /// In tr, this message translates to:
  /// **'Yanıt Süresi (saat)'**
  String get responseDeadline;

  /// No description provided for @deadlineEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Otomatik Deadline Uygula'**
  String get deadlineEnabled;

  /// No description provided for @deadlineEnabledSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Kapalıysa randevu yalnızca slot saati geçince expire olur.'**
  String get deadlineEnabledSubtitle;

  /// No description provided for @deadlineNear.
  ///
  /// In tr, this message translates to:
  /// **'Slot < 3 saat (dakika)'**
  String get deadlineNear;

  /// No description provided for @deadlineMid.
  ///
  /// In tr, this message translates to:
  /// **'Slot 3–24 saat (dakika)'**
  String get deadlineMid;

  /// No description provided for @deadlineFar.
  ///
  /// In tr, this message translates to:
  /// **'Slot > 24 saat (saat)'**
  String get deadlineFar;

  /// No description provided for @deadlineSettingsInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bu ayarlar yalnızca yeni oluşturulan randevuları etkiler. Mevcut randevular etkilenmez.'**
  String get deadlineSettingsInfo;

  /// No description provided for @rejectionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Red'**
  String get rejectionLabel;

  /// No description provided for @cancellationLabel.
  ///
  /// In tr, this message translates to:
  /// **'İptal'**
  String get cancellationLabel;

  /// No description provided for @turkishLabel.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe Etiket'**
  String get turkishLabel;

  /// No description provided for @englishLabel.
  ///
  /// In tr, this message translates to:
  /// **'İngilizce Etiket'**
  String get englishLabel;

  /// No description provided for @rejectionCancellationReasons.
  ///
  /// In tr, this message translates to:
  /// **'Red/İptal Sebepleri'**
  String get rejectionCancellationReasons;

  /// No description provided for @activateUser.
  ///
  /// In tr, this message translates to:
  /// **'{name} {action}?'**
  String activateUser(String action, String name);

  /// No description provided for @accountCreatedAt.
  ///
  /// In tr, this message translates to:
  /// **'Hesap Oluşturma'**
  String get accountCreatedAt;

  /// No description provided for @status.
  ///
  /// In tr, this message translates to:
  /// **'Durum'**
  String get status;

  /// No description provided for @notAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Yok'**
  String get notAvailable;

  /// No description provided for @pendingAppointmentsWarning.
  ///
  /// In tr, this message translates to:
  /// **'Bu öğretim görevlisinin bekleyen randevuları var. Silmek sorunlara yol açabilir.'**
  String get pendingAppointmentsWarning;

  /// No description provided for @importedCount.
  ///
  /// In tr, this message translates to:
  /// **'{imported}/{total} içe aktarıldı'**
  String importedCount(int imported, int total);

  /// No description provided for @importResultSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} öğretim görevlisi başarıyla içe aktarıldı'**
  String importResultSuccess(int count);

  /// No description provided for @failedRows.
  ///
  /// In tr, this message translates to:
  /// **'Başarısız Satırlar'**
  String get failedRows;

  /// No description provided for @row.
  ///
  /// In tr, this message translates to:
  /// **'Satır {number}'**
  String row(int number);

  /// No description provided for @csvExpectedFormat.
  ///
  /// In tr, this message translates to:
  /// **'Beklenen CSV formatı:\nfirstName,lastName,email,password,title,departmentId'**
  String get csvExpectedFormat;

  /// No description provided for @pickFile.
  ///
  /// In tr, this message translates to:
  /// **'Dosya Seç'**
  String get pickFile;

  /// No description provided for @previewAndImport.
  ///
  /// In tr, this message translates to:
  /// **'Önizle ve İçe Aktar'**
  String get previewAndImport;

  /// No description provided for @importing.
  ///
  /// In tr, this message translates to:
  /// **'İçe aktarılıyor...'**
  String get importing;

  /// No description provided for @noValidRows.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli satır bulunamadı'**
  String get noValidRows;

  /// No description provided for @invalidCsvFormat.
  ///
  /// In tr, this message translates to:
  /// **'Geçersiz CSV formatı'**
  String get invalidCsvFormat;

  /// No description provided for @bulkImportDepartments.
  ///
  /// In tr, this message translates to:
  /// **'Bölümleri Toplu İçe Aktar'**
  String get bulkImportDepartments;

  /// No description provided for @departmentCsvFormat.
  ///
  /// In tr, this message translates to:
  /// **'CSV Formatı'**
  String get departmentCsvFormat;

  /// No description provided for @departmentIdInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Satır {row}: id geçersiz (küçük harf ve alt çizgi kullanın, örn. dept_math)'**
  String departmentIdInvalid(int row);

  /// No description provided for @departmentIdExists.
  ///
  /// In tr, this message translates to:
  /// **'Satır {row}: \"{id}\" zaten mevcut — üzerine yazılacak'**
  String departmentIdExists(int row, String id);

  /// No description provided for @departmentImportSuccess.
  ///
  /// In tr, this message translates to:
  /// **'{count} bölüm başarıyla içe aktarıldı'**
  String departmentImportSuccess(int count);

  /// No description provided for @documentIdOptional.
  ///
  /// In tr, this message translates to:
  /// **'Document ID (opsiyonel)'**
  String get documentIdOptional;

  /// No description provided for @documentIdHelper.
  ///
  /// In tr, this message translates to:
  /// **'Boş bırakılırsa otomatik oluşturulur'**
  String get documentIdHelper;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
