// import 'base_language.dart';

// class LanguageTr extends BaseLanguage {
//   @override
//   String get lblGetStarted => 'Başlamak';

//   @override
//   String get lblNext => 'Sonraki';

//   @override
//   String get lblWelcomeBack => 'Tekrar hoşgeldiniz,';

//   @override
//   String get lblWelcomeBackDesc => 'Merhaba, devam etmek için oturum açın!';

//   @override
//   String get lblLogin => 'Giriş yapmak';

//   @override
//   String get lblEmail => 'E -posta';

//   @override
//   String get lblEnterEmail => 'E -posta girin';

//   @override
//   String get lblPassword => 'Şifre';

//   @override
//   String get lblEnterPassword => 'Parolanı Gir';

//   @override
//   String get lblRememberMe => 'Beni Hatırla';

//   @override
//   String get lblForgotPassword => 'Parolanızı mı unuttunuz?';

//   @override
//   String get lblNewUser => 'Yeni kullanıcı?';

//   @override
//   String get lblHome => 'Ev';

//   @override
//   String get lblDiet => 'Diyet';

//   @override
//   String get lblReport => 'Metrikler';

//   @override
//   String get lblProfile => 'Profil';

//   @override
//   String get lblAboutUs => 'Hakkımızda';

//   @override
//   String get lblBlog => 'Bloglar';

//   @override
//   String get lblChangePassword => 'Şifre değiştir';

//   @override
//   String get lblEnterCurrentPwd => 'Güncel şifrenizi giriniz';

//   @override
//   String get lblEnterNewPwd => 'Yeni şifre girin';

//   @override
//   String get lblCurrentPassword => 'Mevcut Şifre';

//   @override
//   String get lblNewPassword => 'Yeni Şifre';

//   @override
//   String get lblConfirmPassword => 'Şifreyi Onayla';

//   @override
//   String get lblEnterConfirmPwd => 'Parolayı Onayla girin';

//   @override
//   String get errorPwdLength => 'Parola uzunluğu 6 dan fazla olmalı';

//   @override
//   String get errorPwdMatch => 'Her iki şifre eşleştirilmelidir';

//   @override
//   String get lblSubmit => 'Göndermek';

//   @override
//   String get lblEditProfile => 'Profili Düzenle';

//   @override
//   String get lblFirstName => 'İlk adı';

//   @override
//   String get lblEnterFirstName => 'Adı girin';

//   @override
//   String get lblEnterLastName => 'Soy adını gir';

//   @override
//   String get lblLastName => 'Soy isim';

//   @override
//   String get lblPhoneNumber => 'Telefon numarası';

//   @override
//   String get lblEnterPhoneNumber => 'Telefon Numarasını Girin';

//   @override
//   String get lblEnterAge => 'Yaşa girmek';

//   @override
//   String get lblAge => 'Yaş';

//   @override
//   String get lblWeight => 'Ağırlık';

//   @override
//   String get lblLbs => 'Lbs';

//   @override
//   String get lblKg => 'KİLOGRAM';

//   @override
//   String get lblEnterWeight => 'Kilo Girin';

//   @override
//   String get lblHeight => 'Yükseklik';

//   @override
//   String get lblFeet => 'AYAK';

//   @override
//   String get lblCm => 'SANTİMETRE';

//   @override
//   String get lblEnterHeight => 'Yüksekliği girin';

//   @override
//   String get lblGender => 'Cinsiyet';

//   @override
//   String get lblSave => 'Kaydetmek';

//   @override
//   String get lblForgotPwdMsg => 'Şifre sıfırlama istemek için lütfen e -posta adresinizi girin';

//   @override
//   String get lblContinue => 'Devam etmek';

//   @override
//   String get lblSelectLanguage => 'Dil seçiniz';

//   @override
//   String get lblNoInternet => 'İnternet yok';

//   @override
//   String get lblContinueWithPhone => 'Telefonla devam et';

//   @override
//   String get lblRcvCode => 'Bir sonraki doğrulamak için 6 haneli kod alacaksınız.';

//   @override
//   String get lblYear => 'Yıl';

//   @override
//   String get lblFavourite => 'Favori';

//   @override
//   String get lblSelectTheme => 'Tema';

//   @override
//   String get lblDeleteAccount => 'Hesabı sil';

//   @override
//   String get lblPrivacyPolicy => 'Gizlilik Politikası';

//   @override
//   String get lblLogout => 'Çıkış Yap';

//   @override
//   String get lblLogoutMsg => 'Şimdi oturum açmak istediğinizden emin misiniz?';

//   @override
//   String get lblVerifyOTP => 'OTP doğrulaması';

//   @override
//   String get lblVerifyProceed => 'Doğrula ve Devam Edin';

//   @override
//   String get lblCode => 'Kod doğrulamasını gönderdik';

//   @override
//   String get lblTellUsAboutYourself => 'Bize kendinden bahset!';

//   @override
//   String get lblAlreadyAccount => 'Zaten hesabınız var mı?';

//   @override
//   String get lblWhtGender => 'Cinsiyetiniz nedir?';

//   @override
//   String get lblMale => 'Erkek';

//   @override
//   String get lblFemale => 'Dişi';

//   @override
//   String get lblHowOld => 'Kaç yaşındasın?';

//   @override
//   String get lblLetUsKnowBetter => 'Bize daha iyi haber ver';

//   @override
//   String get lblLight => 'Işık';

//   @override
//   String get lblDark => 'Karanlık';

//   @override
//   String get lblSystemDefault => 'Sistem varsayılanı';

//   @override
//   String get lblStore => 'Mağaza';

//   @override
//   String get lblPlan => 'Atanan egzersiz ve diyet';

//   @override
//   String get lblAboutApp => 'Uygulama Hakkında';

//   @override
//   String get lblPasswordMsg => 'Yeni şifreniz eski şifreden farklı olmalı';

//   @override
//   String get lblDelete => 'Silmek';

//   @override
//   String get lblCancel => 'İptal etmek';

//   @override
//   String get lblSettings => 'Ayarlar';

//   @override
//   String get lblHeartRate => 'Kalp atış hızı';

//   @override
//   String get lblMonthly => 'Aylık';

//   @override
//   String get lblNoFoundData => 'Veri bulunamadı';

//   @override
//   String get lblTermsOfServices => 'Kullanım Şartları';

//   @override
//   String get lblFollowUs => 'Bizi takip edin';

//   @override
//   String get lblWorkouts => 'Antrenman';

//   @override
//   String get lblChatConfirmMsg => 'Sohbetleri temizlemek ister misiniz?';

//   @override
//   String get lblYes => 'Evet';

//   @override
//   String get lblNo => 'HAYIR';

//   @override
//   String get lblClearConversion => 'Net dönüşüm';

//   @override
//   String get lblChatHintText => 'Size nasıl yardım edebilirim...';

//   @override
//   String get lblTapBackAgainToLeave => 'Ayrılmak için tekrar tekrar dokunun';

//   @override
//   String get lblPro => 'Profesyonel';

//   @override
//   String get lblCalories => 'Kalori';

//   @override
//   String get lblCarbs => 'Karbonhidrat';

//   @override
//   String get lblFat => 'Yağ';

//   @override
//   String get lblProtein => 'Protein';

//   @override
//   String get lblKcal => 'Kcal';

//   @override
//   String get lblIngredients => 'İçindekiler';

//   @override
//   String get lblInstruction => 'Talimat';

//   @override
//   String get lblStartExercise => 'Egzersize başlayın';

//   @override
//   String get lblDuration => 'Süre';

//   @override
//   String get lblBodyParts => 'Vücut kısımları';

//   @override
//   String get lblEquipments => 'Ekipman';

//   @override
//   String get lblHomeWelMsg => 'Her zaman sağlıklı kalın';

//   @override
//   String get lblBodyPartExercise => 'Vücut Parçaları Egzersizleri';

//   @override
//   String get lblEquipmentsExercise => 'Ekipman bazlı egzersizler';

//   @override
//   String get lblLevels => 'Egzersiz seviyeleri';

//   @override
//   String get lblBuyNow => 'Şimdi al';

//   @override
//   String get lblSearchExercise => 'Arama egzersizi';

//   @override
//   String get lblAll => 'Tüm';

//   @override
//   String get lblTips => 'İpuçları';

//   @override
//   String get lblDietCategories => 'Diyet kategorileri';

//   @override
//   String get lblSkip => 'Atlamak';

//   @override
//   String get lblWorkoutType => 'Egzersiz Türü';

//   @override
//   String get lblLevel => 'Seviyesi';

//   @override
//   String get lblBmi => 'BMI';

//   @override
//   String get lblCopiedToClipboard => 'Panoya kopyalandı';

//   @override
//   String get lblFullBodyWorkout => 'Tam vücut egzersizi';

//   @override
//   String get lblTypes => 'Türler';

//   @override
//   String get lblClearAll => 'Hepsini iptal et';

//   @override
//   String get lblSelectAll => 'Hepsini seç';

//   @override
//   String get lblShowResult => 'Sonucu göster';

//   @override
//   String get lblSelectLevels => 'Seviyeleri seçin';

//   @override
//   String get lblUpdate => 'Güncelleme';

//   @override
//   String get lblSteps => 'Adım';

//   @override
//   String get lblPackageTitle => 'Premium Olun Sınırsız Erişim Alın';

//   @override
//   String get lblPackageTitle1 => 'Reklamlar ve kısıtlamalar olmadan egzersiz erişiminin tadını çıkarın';

//   @override
//   String get lblSubscriptionPlans => 'Abonelik planları';

//   @override
//   String get lblSubscribe => 'Abone';

//   @override
//   String get lblActive => 'Aktif';

//   @override
//   String get lblHistory => 'Tarih';

//   @override
//   String get lblSubscriptionMsg => 'Henüz abone olmadın';

//   @override
//   String get lblCancelSubscription => 'Aboneliği iptal et';

//   @override
//   String get lblViewPlans => 'Planları Görüntüle';

//   @override
//   String get lblHey => 'Hey,';

//   @override
//   String get lblRepeat => 'Tekrarlamak';

//   @override
//   String get lblEveryday => 'Her gün';

//   @override
//   String get lblReminderName => 'Hatırlatma Adı';

//   @override
//   String get lblDescription => 'Tanım';

//   @override
//   String get lblSearch => 'Aramak';

//   @override
//   String get lblTopFitnessReads => 'En iyi fitness okurlar';

//   @override
//   String get lblTrendingBlogs => 'Trend bloglar';

//   @override
//   String get lblBestDietDiscoveries => 'En iyi diyet keşifleri';

//   @override
//   String get lblDietaryOptions => 'Diyet seçenekleri';

//   @override
//   String get lblFav => 'Tercih Edilen Egzersizler ve Beslenme';

//   @override
//   String get lblBreak => 'Mutlu mola 😊';

//   @override
//   String get lblProductCategory => 'Fitness Aksesuar Kategorisi';

//   @override
//   String get lblProductList => 'Fitness aksesuarları';

//   @override
//   String get lblTipsInst => 'İpuçları ve Talimatlar';

//   @override
//   String get lblContactAdmin => 'Yöneticiye İletişim';

//   @override
//   String get lblOr => 'Veya';

//   @override
//   String get lblRegisterNow => 'Şimdi üye Ol';

//   @override
//   String get lblDailyReminders => 'Günlük Hatırlatıcılar';

//   @override
//   String get lblPayments => 'Ödemeler';

//   @override
//   String get lblPay => 'Ödemek';

//   @override
//   String get lblAppThemes => 'Uygulama temaları';

//   @override
//   String get lblTotalSteps => 'Toplam Adımlar';

//   @override
//   String get lblDate => 'Tarih';

//   @override
//   String get lblDeleteAccountMSg => 'Silmek istediğinden emin misin?';

//   @override
//   String get lblHint => '50';

//   @override
//   String get lblAdd => 'Eklemek';

//   @override
//   String get lblNotifications => 'Bildirimler';

//   @override
//   String get lblNotificationEmpty => 'Yeni bildirim yok';

//   @override
//   String get lblQue1 => 'Yeni başlayan olarak bir fitness rutinine nasıl başlayabilirim?';

//   @override
//   String get lblQue2 => 'Fitness ve kilo yönetimi için bazı sağlıklı beslenme ipuçları nelerdir?';

//   @override
//   String get lblQue3 => 'Egzersiz ve diyet yoluyla kilo vermenin en iyi yolu nedir?';

//   @override
//   String get lblFitBot => 'Fitbot';

//   @override
//   String get lblG => 'G';

//   @override
//   String get lblEnterText => 'Lütfen biraz metin girin';

//   @override
//   String get lblYourPlanValid => 'Planınız geçerli';

//   @override
//   String get lblTo => 'ile';

//   @override
//   String get lblDone => 'Tamamlamak';

//   @override
//   String get lblSets => 'Setler';

//   @override
//   String get lblReps => 'Reps';

//   @override
//   String get lblSecond => 'Saniye';

//   @override
//   String get lblSuccessMsg => 'Başarıyla tamamlandı:)';

//   @override
//   String get lblPaymentFailed => 'Ödeme başarısız';

//   @override
//   String get lblSuccess => 'Başarı';

//   @override
//   String get lblWorkoutLevel => 'Egzersiz seviyesi';

//   @override
//   String get lblFavoriteWorkoutAndNutristions => 'Favoriler Egzersiz ve Beslenme';

//   @override
//   String get lblShop => 'Mağaza';

//   @override
//   String get lblDeleteMsg => 'Hesabınızı kalıcı olarak kaldırmak istediğinizden emin misiniz?';

//   @override
//   String get lblSelectPlanToContinue => 'Devam etmek için bir plan seçin';

//   @override
//   String get lblResultNoFound => 'Üzgünüm, sonuç bulunamadı';

//   @override
//   String get lblExerciseNoFound => 'Üzgünüm, egzersiz bulunamadı';

//   @override
//   String get lblBlogNoFound => 'Üzgünüm, blog bulunamadı';

//   @override
//   String get lblWorkoutNoFound => 'Üzgünüm, egzersiz bulunamadı "';

//   @override
//   String get lblTenSecondRemaining => 'Kalan on saniye';

//   @override
//   String get lblThree => 'Üç';

//   @override
//   String get lblTwo => 'İki';

//   @override
//   String get lblOne => 'Bir';

//   @override
//   String get lblExerciseDone => 'Yapılan Egzersiz';

//   @override
//   String get lblMonth => 'Ay';

//   @override
//   String get lblDay => 'Gün';

//   @override
//   String get lblPushUp => '1 dakikada şınav';

//   @override
//   String get lblEnterReminderName => 'Hatırlatma Adını Girin';

//   @override
//   String get lblEnterDescription => 'Açıklama girin';

//   @override
//   String get lblMetricsSettings => 'Metrik ayarları';
// }
