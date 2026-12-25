// import 'base_language.dart';

// class LanguageFr extends BaseLanguage {
//   @override
//   String get lblGetStarted => 'Commencer';

//   @override
//   String get lblNext => 'Suivant';

//   @override
//   String get lblWelcomeBack => 'Content de te revoir,';

//   @override
//   String get lblWelcomeBackDesc => 'Bonjour, connectez-vous pour continuer!';

//   @override
//   String get lblLogin => 'Se connecter';

//   @override
//   String get lblEmail => 'E-mail';

//   @override
//   String get lblEnterEmail => 'Entrer le courrier électronique';

//   @override
//   String get lblPassword => 'Mot de passe';

//   @override
//   String get lblEnterPassword => 'Entrer le mot de passe';

//   @override
//   String get lblRememberMe => 'Souviens-toi de moi';

//   @override
//   String get lblForgotPassword => 'Mot de passe oublié?';

//   @override
//   String get lblNewUser => 'Nouvel utilisateur?';

//   @override
//   String get lblHome => 'Maison';

//   @override
//   String get lblDiet => 'Régime';

//   @override
//   String get lblReport => 'Métrique';

//   @override
//   String get lblProfile => 'Profil';

//   @override
//   String get lblAboutUs => 'À propos de nous';

//   @override
//   String get lblBlog => 'Blogs';

//   @override
//   String get lblChangePassword => 'Changer le mot de passe';

//   @override
//   String get lblEnterCurrentPwd => 'Entrer le mot de passe actuel';

//   @override
//   String get lblEnterNewPwd => 'Entrez un nouveau mot de passe';

//   @override
//   String get lblCurrentPassword => 'Mot de passe actuel';

//   @override
//   String get lblNewPassword => 'nouveau mot de passe';

//   @override
//   String get lblConfirmPassword => 'Confirmez le mot de passe';

//   @override
//   String get lblEnterConfirmPwd => 'Entrez le mot de passe Confirmer';

//   @override
//   String get errorPwdLength => 'La longueur du mot de passe devrait dépasser 6';

//   @override
//   String get errorPwdMatch => 'Les deux mot de passe doivent être adaptés';

//   @override
//   String get lblSubmit => 'Soumettre';

//   @override
//   String get lblEditProfile => 'Editer le profil';

//   @override
//   String get lblFirstName => 'Prénom';

//   @override
//   String get lblEnterFirstName => 'Entrez votre prénom';

//   @override
//   String get lblEnterLastName => 'Entrer le nom de famille';

//   @override
//   String get lblLastName => 'Nom de famille';

//   @override
//   String get lblPhoneNumber => 'Numéro de téléphone';

//   @override
//   String get lblEnterPhoneNumber => 'Entrez le numéro de téléphone';

//   @override
//   String get lblEnterAge => 'Entrer dans l âge';

//   @override
//   String get lblAge => 'Âge';

//   @override
//   String get lblWeight => 'Poids';

//   @override
//   String get lblLbs => 'KG';

//   @override
//   String get lblKg => 'KG';

//   @override
//   String get lblEnterWeight => 'Prendre le poids';

//   @override
//   String get lblHeight => 'Hauteur';

//   @override
//   String get lblFeet => 'PIEDS';

//   @override
//   String get lblCm => 'CM';

//   @override
//   String get lblEnterHeight => 'Entrer la hauteur';

//   @override
//   String get lblGender => 'Genre';

//   @override
//   String get lblSave => 'Sauvegarder';

//   @override
//   String get lblForgotPwdMsg => 'Veuillez saisir votre adresse e-mail pour demander une réinitialisation du mot de passe';

//   @override
//   String get lblContinue => 'Continuer';

//   @override
//   String get lblSelectLanguage => 'Choisissez la langue';

//   @override
//   String get lblNoInternet => 'Pas d Internet';

//   @override
//   String get lblContinueWithPhone => 'Continuer avec le téléphone';

//   @override
//   String get lblRcvCode => 'Vous recevrez du code à 6 chiffres pour vérifier ensuite.';

//   @override
//   String get lblYear => 'Année';

//   @override
//   String get lblFavourite => 'Préféré';

//   @override
//   String get lblSelectTheme => 'Thème';

//   @override
//   String get lblDeleteAccount => 'Supprimer le compte';

//   @override
//   String get lblPrivacyPolicy => 'politique de confidentialité';

//   @override
//   String get lblLogout => 'Se déconnecter';

//   @override
//   String get lblLogoutMsg => 'Êtes-vous certain que vous souhaitez vous déconnecter maintenant?';

//   @override
//   String get lblVerifyOTP => 'Vérification OTP';

//   @override
//   String get lblVerifyProceed => 'Vérifier et procéder';

//   @override
//   String get lblCode => 'Nous avons envoyé la vérification du code à';

//   @override
//   String get lblTellUsAboutYourself => 'Parlez nous de vous!';

//   @override
//   String get lblAlreadyAccount => 'Vous avez déjà un compte?';

//   @override
//   String get lblWhtGender => 'Quel est ton genre?';

//   @override
//   String get lblMale => 'Mâle';

//   @override
//   String get lblFemale => 'Femelle';

//   @override
//   String get lblHowOld => 'Quel âge as-tu?';

//   @override
//   String get lblLetUsKnowBetter => 'Dites-nous mieux';

//   @override
//   String get lblLight => 'Lumière';

//   @override
//   String get lblDark => 'Sombre';

//   @override
//   String get lblSystemDefault => 'Défaillance du système';

//   @override
//   String get lblStore => 'Magasin';

//   @override
//   String get lblPlan => 'Entraînement et régime attribués';

//   @override
//   String get lblAboutApp => 'À propos de l application';

//   @override
//   String get lblPasswordMsg => 'Votre nouveau mot de passe doit être différent de l ancien mot de passe';

//   @override
//   String get lblDelete => 'Supprimer';

//   @override
//   String get lblCancel => 'Annuler';

//   @override
//   String get lblSettings => 'Paramètres';

//   @override
//   String get lblHeartRate => 'Rythme cardiaque';

//   @override
//   String get lblMonthly => 'Mensuel';

//   @override
//   String get lblNoFoundData => 'Aucune donnée disponible';

//   @override
//   String get lblTermsOfServices => 'Conditions d utilisation';

//   @override
//   String get lblFollowUs => 'Suivez-nous';

//   @override
//   String get lblWorkouts => 'Séances d entraînement';

//   @override
//   String get lblChatConfirmMsg => 'Voulez-vous effacer les conversations?';

//   @override
//   String get lblYes => 'Oui';

//   @override
//   String get lblNo => 'Non';

//   @override
//   String get lblClearConversion => 'Conversion claire';

//   @override
//   String get lblChatHintText => 'Comment puis-je t aider...';

//   @override
//   String get lblTapBackAgainToLeave => 'Rapprochez à nouveau pour partir';

//   @override
//   String get lblPro => 'Pro';

//   @override
//   String get lblCalories => 'Calories';

//   @override
//   String get lblCarbs => 'Crabes';

//   @override
//   String get lblFat => 'Graisse';

//   @override
//   String get lblProtein => 'Protéine';

//   @override
//   String get lblKcal => 'Kcal';

//   @override
//   String get lblIngredients => 'Ingrédients';

//   @override
//   String get lblInstruction => 'Instruction';

//   @override
//   String get lblStartExercise => 'Commencer à faire de l exercice';

//   @override
//   String get lblDuration => 'Durée';

//   @override
//   String get lblBodyParts => 'Parties du corps';

//   @override
//   String get lblEquipments => 'Équipement';

//   @override
//   String get lblHomeWelMsg => 'Rester en bonne santé toujours';

//   @override
//   String get lblBodyPartExercise => 'Exercices de parties du corps';

//   @override
//   String get lblEquipmentsExercise => 'Exercices basés sur l équipement';

//   @override
//   String get lblLevels => 'Niveaux d entraînement';

//   @override
//   String get lblBuyNow => 'Acheter maintenant';

//   @override
//   String get lblSearchExercise => 'Exercice de recherche';

//   @override
//   String get lblAll => 'Tous';

//   @override
//   String get lblTips => 'Conseils';

//   @override
//   String get lblDietCategories => 'Catégories de régime';

//   @override
//   String get lblSkip => 'Sauter';

//   @override
//   String get lblWorkoutType => 'Type d entraînement';

//   @override
//   String get lblLevel => 'Niveau';

//   @override
//   String get lblBmi => 'IMC';

//   @override
//   String get lblCopiedToClipboard => 'Copié dans le presse-papier';

//   @override
//   String get lblFullBodyWorkout => 'Entraînement complet du corps';

//   @override
//   String get lblTypes => 'Les types';

//   @override
//   String get lblClearAll => 'Annuler tout';

//   @override
//   String get lblSelectAll => 'Tout sélectionner';

//   @override
//   String get lblShowResult => 'Afficher le résultat';

//   @override
//   String get lblSelectLevels => 'Sélectionner des niveaux';

//   @override
//   String get lblUpdate => 'Mise à jour';

//   @override
//   String get lblSteps => 'Pas';

//   @override
//   String get lblPackageTitle => 'Être premium obtenir un accès illimité';

//   @override
//   String get lblPackageTitle1 => 'Profitez de laccès à lentraînement sans annonces et restrictions';

//   @override
//   String get lblSubscriptionPlans => 'Plans d abonnement';

//   @override
//   String get lblSubscribe => 'S abonner';

//   @override
//   String get lblActive => 'Actif';

//   @override
//   String get lblHistory => 'Histoire';

//   @override
//   String get lblSubscriptionMsg => 'Vous ne vous êtes pas encore abonné';

//   @override
//   String get lblCancelSubscription => 'Annuler labonnement';

//   @override
//   String get lblViewPlans => 'Afficher les plans';

//   @override
//   String get lblHey => 'Hé,';

//   @override
//   String get lblRepeat => 'Répéter';

//   @override
//   String get lblEveryday => 'Tous les jours';

//   @override
//   String get lblReminderName => 'Nom de rappel';

//   @override
//   String get lblDescription => 'Description';

//   @override
//   String get lblSearch => 'Recherche';

//   @override
//   String get lblTopFitnessReads => 'Lecture des lectures de fitness supérieures';

//   @override
//   String get lblTrendingBlogs => 'Blogs tendance';

//   @override
//   String get lblBestDietDiscoveries => 'Meilleures découvertes de régime';

//   @override
//   String get lblDietaryOptions => 'Options diététiques';

//   @override
//   String get lblFav => 'Entraînements et nutrition préférés';

//   @override
//   String get lblBreak => 'Pause béatitude 😊';

//   @override
//   String get lblProductCategory => 'Catégorie accessoire de fitness';

//   @override
//   String get lblProductList => 'Accessoires de fitness';

//   @override
//   String get lblTipsInst => 'Conseils et instructions';

//   @override
//   String get lblContactAdmin => 'Contact avec l administrateur';

//   @override
//   String get lblOr => 'Ou';

//   @override
//   String get lblRegisterNow => 'S inscrire maintenant';

//   @override
//   String get lblDailyReminders => 'Rappels quotidiens';

//   @override
//   String get lblPayments => 'Paiements';

//   @override
//   String get lblPay => 'Payer';

//   @override
//   String get lblAppThemes => 'Thèmes de l application';

//   @override
//   String get lblTotalSteps => 'Total des étapes';

//   @override
//   String get lblDate => 'Date';

//   @override
//   String get lblDeleteAccountMSg => 'Êtes-vous sûr de vouloir supprimer le';

//   @override
//   String get lblHint => '50';

//   @override
//   String get lblAdd => 'Ajouter';

//   @override
//   String get lblNotifications => 'Notifications';

//   @override
//   String get lblNotificationEmpty => 'Pas de nouvelles notifications';

//   @override
//   String get lblQue1 => 'Comment puis-je démarrer une routine de fitness en tant que débutant?';

//   @override
//   String get lblQue2 => 'Quels sont les conseils nutritionnels sains pour la fitness et la gestion du poids?';

//   @override
//   String get lblQue3 => 'Quelle est la meilleure façon de perdre du poids grâce à lexercice et à l alimentation?';

//   @override
//   String get lblFitBot => 'Fitbot';

//   @override
//   String get lblG => 'g';

//   @override
//   String get lblEnterText => 'Veuillez saisir du texte';

//   @override
//   String get lblYourPlanValid => 'Votre plan valide';

//   @override
//   String get lblTo => 'à';

//   @override
//   String get lblDone => 'Fait';

//   @override
//   String get lblSets => 'Sets';

//   @override
//   String get lblReps => 'Représentants';

//   @override
//   String get lblSecond => 'Deuxième';

//   @override
//   String get lblSuccessMsg => 'Fait avec succès :)';

//   @override
//   String get lblPaymentFailed => 'Paiement Faild';

//   @override
//   String get lblSuccess => 'Succès';

//   @override
//   String get lblWorkoutLevel => 'Niveau d entraînement';

//   @override
//   String get lblFavoriteWorkoutAndNutristions => 'Entraînement et nutrition des favoris';

//   @override
//   String get lblShop => 'Boutique';

//   @override
//   String get lblDeleteMsg => 'Êtes-vous certain que vous souhaitez supprimer définitivement votre compte?';

//   @override
//   String get lblSelectPlanToContinue => 'Sélectionnez un plan pour continuer';

//   @override
//   String get lblResultNoFound => 'Désolé, aucun résultat trouvé';

//   @override
//   String get lblExerciseNoFound => 'Désolé, aucun exercice trouvé';

//   @override
//   String get lblBlogNoFound => 'Désolé, aucun blog trouvé';

//   @override
//   String get lblWorkoutNoFound => 'Désolé, aucun entraînement trouvé "';

//   @override
//   String get lblTenSecondRemaining => 'dix secondes restantes';

//   @override
//   String get lblThree => 'Trois';

//   @override
//   String get lblTwo => 'Deux';

//   @override
//   String get lblOne => 'Un';

//   @override
//   String get lblExerciseDone => 'Exercice fait';

//   @override
//   String get lblMonth => 'Mois';

//   @override
//   String get lblDay => 'Jour';

//   @override
//   String get lblPushUp => 'Push ups en 1 minute';

//   @override
//   String get lblEnterReminderName => 'Entrez le nom du rappel';

//   @override
//   String get lblEnterDescription => 'Entrez description';

//   @override
//   String get lblMetricsSettings => 'Paramètres de métriques';
// }
