class AppStrings {
  static const Map<String, Map<String, String>> _strings = {
    // App
    'appTitle': {'en': 'Smart Wardrobe', 'ru': 'Умный Гардероб'},

    // Auth - Login
    'email': {'en': 'Email', 'ru': 'Эл. почта'},
    'password': {'en': 'Password', 'ru': 'Пароль'},
    'login': {'en': 'Login', 'ru': 'Войти'},
    'noAccountRegister': {'en': "Don't have an account? Register", 'ru': 'Нет аккаунта? Зарегистрироваться'},
    'forgotPassword': {'en': 'Forgot password?', 'ru': 'Забыли пароль?'},
    'resetPassword': {'en': 'Reset Password', 'ru': 'Восстановление пароля'},
    'newPassword': {'en': 'New Password', 'ru': 'Новый пароль'},
    'resetCode': {'en': 'Reset code', 'ru': 'Код восстановления'},
    'sendCode': {'en': 'Send code', 'ru': 'Отправить код'},
    'codeMustBe6': {'en': 'Code must be 6 digits', 'ru': 'Код должен состоять из 6 цифр'},
    'passwordResetSuccess': {'en': 'Password updated. You can now log in.', 'ru': 'Пароль обновлен. Теперь можно войти.'},
    'invalidEmail': {'en': 'Invalid email', 'ru': 'Некорректный email'},
    'minChars': {'en': 'Min 8 characters', 'ru': 'Минимум 8 символов'},

    // Auth - Register
    'createAccount': {'en': 'Create Account', 'ru': 'Создать аккаунт'},
    'firstName': {'en': 'First Name', 'ru': 'Имя'},
    'lastName': {'en': 'Last Name', 'ru': 'Фамилия'},
    'register': {'en': 'Register', 'ru': 'Зарегистрироваться'},
    'haveAccountLogin': {'en': 'Already have an account? Login', 'ru': 'Уже есть аккаунт? Войти'},
    'required': {'en': 'Required', 'ru': 'Обязательное поле'},
    'needUppercase': {'en': 'Need an uppercase letter', 'ru': 'Нужна заглавная буква'},
    'needLowercase': {'en': 'Need a lowercase letter', 'ru': 'Нужна строчная буква'},
    'needDigit': {'en': 'Need a digit', 'ru': 'Нужна цифра'},
    'cityOptional': {'en': 'City (optional)', 'ru': 'Город (необязательно)'},

    // Navigation
    'navWardrobe': {'en': 'Wardrobe', 'ru': 'Гардероб'},
    'navOutfits': {'en': 'Outfits', 'ru': 'Образы'},
    'navProfile': {'en': 'Profile', 'ru': 'Профиль'},

    // Wardrobe
    'myWardrobe': {'en': 'My Wardrobe', 'ru': 'Мой гардероб'},
    'wardrobeEmpty': {'en': 'Your wardrobe is empty', 'ru': 'Ваш гардероб пуст'},
    'wardrobeAddFirst': {'en': 'Tap + to add your first item', 'ru': 'Нажмите +, чтобы добавить первую вещь'},
    'retry': {'en': 'Retry', 'ru': 'Повторить'},
    'refresh': {'en': 'Refresh', 'ru': 'Обновить'},
    'noResults': {'en': 'Nothing found. Try another search or filter.', 'ru': 'Ничего не найдено. Измените поиск или фильтр.'},
    'searchHint': {'en': 'Search by name, brand, or tags', 'ru': 'Поиск по названию, бренду или тегам'},

    // Categories
    'catAll': {'en': 'All', 'ru': 'Все'},
    'catTop': {'en': 'Top', 'ru': 'Верх'},
    'catBottom': {'en': 'Bottom', 'ru': 'Низ'},
    'catShoes': {'en': 'Shoes', 'ru': 'Обувь'},
    'catOuterwear': {'en': 'Outerwear', 'ru': 'Верхняя одежда'},
    'catAccessory': {'en': 'Accessory', 'ru': 'Аксессуар'},
    'catDress': {'en': 'Dress', 'ru': 'Платье'},
    'catSportswear': {'en': 'Sportswear', 'ru': 'Спортивная одежда'},
    'catUnderwear': {'en': 'Underwear', 'ru': 'Нижнее белье'},

    // Add Item
    'addItem': {'en': 'Add Item', 'ru': 'Добавить вещь'},
    'tapToAddPhoto': {'en': 'Tap to add photo', 'ru': 'Нажмите для добавления фото'},
    'name': {'en': 'Name', 'ru': 'Название'},
    'brandOptional': {'en': 'Brand (optional)', 'ru': 'Бренд (необязательно)'},
    'category': {'en': 'Category', 'ru': 'Категория'},
    'season': {'en': 'Season', 'ru': 'Сезон'},
    'style': {'en': 'Style', 'ru': 'Стиль'},
    'color': {'en': 'Color', 'ru': 'Цвет'},
    'pattern': {'en': 'Pattern', 'ru': 'Узор'},
    'material': {'en': 'Material', 'ru': 'Материал'},
    'notesOptional': {'en': 'Notes (optional)', 'ru': 'Заметки (необязательно)'},
    'tagsOptional': {'en': 'Tags, comma separated (optional)', 'ru': 'Теги через запятую (необязательно)'},
    'addToWardrobe': {'en': 'Add to Wardrobe', 'ru': 'Добавить в гардероб'},

    // Item Detail
    'itemDetails': {'en': 'Item Details', 'ru': 'Подробности'},
    'deleteItem': {'en': 'Delete Item', 'ru': 'Удалить вещь'},
    'deleteConfirm': {'en': 'Are you sure you want to delete', 'ru': 'Вы уверены, что хотите удалить'},
    'cancel': {'en': 'Cancel', 'ru': 'Отмена'},
    'delete': {'en': 'Delete', 'ru': 'Удалить'},
    'addPhoto': {'en': 'Add Photo', 'ru': 'Добавить фото'},
    'replacePhoto': {'en': 'Replace Photo', 'ru': 'Заменить фото'},
    'worn': {'en': 'Worn', 'ru': 'Надето'},
    'lastWorn': {'en': 'Last Worn', 'ru': 'Последний раз'},
    'never': {'en': 'Never', 'ru': 'Никогда'},
    'notes': {'en': 'Notes', 'ru': 'Заметки'},
    'itemNotFound': {'en': 'Item not found', 'ru': 'Вещь не найдена'},

    // Outfits
    'outfitRecommendations': {'en': 'Outfit Recommendations', 'ru': 'Рекомендации образов'},
    'outfitHowItWorks': {
      'en': 'How it works: choose a mood or use auto-pick. The app combines your wardrobe items and weather context.',
      'ru': 'Как это работает: выберите настроение или используйте авто-подбор. Приложение комбинирует ваши вещи и контекст погоды.'
    },
    'generateOutfits': {'en': 'Generate outfits', 'ru': 'Подобрать образы'},
    'outfitHistory': {'en': 'Outfit History', 'ru': 'История образов'},
    'selectMoodHint': {'en': 'Select your mood to get outfit suggestions', 'ru': 'Выберите настроение для подбора образа'},
    'noMoreOutfits': {'en': 'No more outfits to show', 'ru': 'Больше образов нет'},
    'addMoreItems': {'en': 'Add more items to your wardrobe!', 'ru': 'Добавьте больше вещей в гардероб!'},
    'historyEmpty': {'en': 'History is empty', 'ru': 'История пуста'},
    'score': {'en': 'Score', 'ru': 'Оценка'},
    'stylistHintTitle': {'en': 'AI Stylist tip', 'ru': 'Совет AI-стилиста'},
    'stylistHintDefault': {
      'en': 'Choose your mood and weather-aware outfits will be suggested automatically.',
      'ru': 'Выберите настроение, и приложение предложит образ с учетом погоды.'
    },
    'items': {'en': 'items', 'ru': 'вещ.'},
    'liked': {'en': 'Liked', 'ru': 'Понравилось'},
    'disliked': {'en': 'Disliked', 'ru': 'Не понравилось'},
    'andMore': {'en': 'and {count} more', 'ru': 'и ещё {count}'},

    // Moods
    'moodEnergetic': {'en': 'Energetic', 'ru': 'Энергичный'},
    'moodRelaxed': {'en': 'Relaxed', 'ru': 'Расслабленный'},
    'moodConfident': {'en': 'Confident', 'ru': 'Уверенный'},
    'moodCreative': {'en': 'Creative', 'ru': 'Творческий'},
    'moodProfessional': {'en': 'Professional', 'ru': 'Деловой'},
    'moodRomantic': {'en': 'Romantic', 'ru': 'Романтичный'},
    'moodAdventurous': {'en': 'Adventurous', 'ru': 'Авантюрный'},
    'moodCozy': {'en': 'Cozy', 'ru': 'Уютный'},

    // Profile
    'profile': {'en': 'Profile', 'ru': 'Профиль'},
    'editProfile': {'en': 'Edit Profile', 'ru': 'Редактировать профиль'},
    'stylePreferences': {'en': 'Style Preferences', 'ru': 'Предпочтения стиля'},
    'settings': {'en': 'Settings', 'ru': 'Настройки'},
    'logout': {'en': 'Logout', 'ru': 'Выйти'},
    'city': {'en': 'City', 'ru': 'Город'},
    'save': {'en': 'Save', 'ru': 'Сохранить'},

    // Style Preferences
    'preferredStyles': {'en': 'Preferred Styles', 'ru': 'Предпочитаемые стили'},
    'preferredColors': {'en': 'Preferred Colors', 'ru': 'Предпочитаемые цвета'},
    'defaultMood': {'en': 'Default Mood', 'ru': 'Настроение по умолчанию'},
    'preferComfort': {'en': 'Prefer Comfort', 'ru': 'Предпочитать комфорт'},
    'avoidRepetition': {'en': 'Avoid Repetition', 'ru': 'Избегать повторений'},
    'savePreferences': {'en': 'Save Preferences', 'ru': 'Сохранить предпочтения'},
    'preferencesSaved': {'en': 'Preferences saved!', 'ru': 'Предпочтения сохранены!'},

    // Weather
    'feelsLike': {'en': 'Feels', 'ru': 'Ощущается'},
    'humidity': {'en': 'humidity', 'ru': 'влажность'},
    'lookingAtWeather': {'en': 'Checking the sky…', 'ru': 'Смотрим на небо…'},
    'weatherUnavailable': {
      'en': 'Weather is unavailable right now.',
      'ru': 'Погода сейчас недоступна.'
    },

    // Settings
    'settingsTitle': {'en': 'Settings', 'ru': 'Настройки'},
    'appearance': {'en': 'Appearance', 'ru': 'Внешний вид'},
    'theme': {'en': 'Theme', 'ru': 'Тема'},
    'language': {'en': 'Language', 'ru': 'Язык'},
    'english': {'en': 'English', 'ru': 'English'},
    'russian': {'en': 'Russian', 'ru': 'Русский'},

    // Theme names

    // Seasons
    'seaSpring': {'en': 'Spring', 'ru': 'Весна'},
    'seaSummer': {'en': 'Summer', 'ru': 'Лето'},
    'seaAutumn': {'en': 'Autumn', 'ru': 'Осень'},
    'seaWinter': {'en': 'Winter', 'ru': 'Зима'},
    'seaAllSeason': {'en': 'All Season', 'ru': 'Всесезонное'},

    // Clothing styles
    'stylCasual': {'en': 'Casual', 'ru': 'Повседневный'},
    'stylFormal': {'en': 'Formal', 'ru': 'Официальный'},
    'stylSport': {'en': 'Sport', 'ru': 'Спортивный'},
    'stylSporty': {'en': 'Sporty', 'ru': 'Спортивный'},
    'stylBusiness': {'en': 'Business', 'ru': 'Деловой'},
    'stylStreetwear': {'en': 'Streetwear', 'ru': 'Стритвир'},
    'stylBohemian': {'en': 'Bohemian', 'ru': 'Богемный'},
    'stylClassic': {'en': 'Classic', 'ru': 'Классический'},
    'stylMinimalist': {'en': 'Minimalist', 'ru': 'Минималистичный'},
    'stylRomantic': {'en': 'Romantic', 'ru': 'Романтичный'},
    'stylGrunge': {'en': 'Grunge', 'ru': 'Гранж'},

    // Colors
    'colBlack': {'en': 'Black', 'ru': 'Чёрный'},
    'colWhite': {'en': 'White', 'ru': 'Белый'},
    'colGrey': {'en': 'Grey', 'ru': 'Серый'},
    'colGray': {'en': 'Gray', 'ru': 'Серый'},
    'colNavy': {'en': 'Navy', 'ru': 'Тёмно-синий'},
    'colBlue': {'en': 'Blue', 'ru': 'Синий'},
    'colRed': {'en': 'Red', 'ru': 'Красный'},
    'colGreen': {'en': 'Green', 'ru': 'Зелёный'},
    'colYellow': {'en': 'Yellow', 'ru': 'Жёлтый'},
    'colOrange': {'en': 'Orange', 'ru': 'Оранжевый'},
    'colPink': {'en': 'Pink', 'ru': 'Розовый'},
    'colPurple': {'en': 'Purple', 'ru': 'Фиолетовый'},
    'colBrown': {'en': 'Brown', 'ru': 'Коричневый'},
    'colBeige': {'en': 'Beige', 'ru': 'Бежевый'},
    'colBurgundy': {'en': 'Burgundy', 'ru': 'Бордовый'},
    'colTeal': {'en': 'Teal', 'ru': 'Бирюзовый'},
    'colOlive': {'en': 'Olive', 'ru': 'Оливковый'},
    'colLightBlue': {'en': 'Light Blue', 'ru': 'Голубой'},
    'colCoral': {'en': 'Coral', 'ru': 'Коралловый'},
    'colGold': {'en': 'Gold', 'ru': 'Золотой'},
    'colSilver': {'en': 'Silver', 'ru': 'Серебряный'},
    'colMulticolor': {'en': 'Multicolor', 'ru': 'Многоцветный'},

    // Patterns
    'patSolid': {'en': 'Solid', 'ru': 'Однотонный'},
    'patStriped': {'en': 'Striped', 'ru': 'Полосатый'},
    'patPlaid': {'en': 'Plaid', 'ru': 'Клетчатый'},
    'patFloral': {'en': 'Floral', 'ru': 'Цветочный'},
    'patPolka': {'en': 'Polka Dot', 'ru': 'В горошек'},
    'patAbstract': {'en': 'Abstract', 'ru': 'Абстрактный'},
    'patGeometric': {'en': 'Geometric', 'ru': 'Геометрический'},
    'patCamo': {'en': 'Camo', 'ru': 'Камуфляж'},
    'patAnimal': {'en': 'Animal Print', 'ru': 'Анималистичный'},
    'patGraphic': {'en': 'Graphic', 'ru': 'Графический'},

    // Materials
    'matCotton': {'en': 'Cotton', 'ru': 'Хлопок'},
    'matPolyester': {'en': 'Polyester', 'ru': 'Полиэстер'},
    'matWool': {'en': 'Wool', 'ru': 'Шерсть'},
    'matSilk': {'en': 'Silk', 'ru': 'Шёлк'},
    'matDenim': {'en': 'Denim', 'ru': 'Деним'},
    'matLeather': {'en': 'Leather', 'ru': 'Кожа'},
    'matLinen': {'en': 'Linen', 'ru': 'Лён'},
    'matNylon': {'en': 'Nylon', 'ru': 'Нейлон'},
    'matCashmere': {'en': 'Cashmere', 'ru': 'Кашемир'},
    'matSuede': {'en': 'Suede', 'ru': 'Замша'},
    'matFleece': {'en': 'Fleece', 'ru': 'Флис'},
    'matVelvet': {'en': 'Velvet', 'ru': 'Бархат'},
    'matSynthetic': {'en': 'Synthetic', 'ru': 'Синтетика'},

    // Bloc success messages (used as keys)
    'itemAdded': {'en': 'Item added successfully', 'ru': 'Вещь успешно добавлена'},
    'itemDeleted': {'en': 'Item deleted', 'ru': 'Вещь удалена'},
    'photoUploaded': {'en': 'Photo uploaded', 'ru': 'Фото загружено'},
    'itemAddedPhotoFailed': {
      'en': 'Item added, but the photo could not be uploaded',
      'ru': 'Вещь добавлена, но фото загрузить не удалось'
    },
    'profileSaved': {'en': 'Profile updated', 'ru': 'Профиль обновлен'},

    // Atelier redesign
    'railTipTitle': {'en': 'Atelier tip', 'ru': 'Совет ателье'},
    'railTipBody': {'en': 'A good outfit starts with what you already own.', 'ru': 'Хороший образ начинается с того, что уже есть в шкафу.'},
    'loginSubtitle': {'en': 'Your closet, your moods, and a stylist that never sleeps.', 'ru': 'Ваш гардероб, ваши настроения и стилист, который не спит.'},
    'signingIn': {'en': 'Signing in…', 'ru': 'Входим…'},
    'resetSubtitle': {'en': 'We will send a 6-digit code to your email. For local demos the code is shown right away.', 'ru': 'Отправим 6-значный код на почту. В локальной демо-версии код показывается сразу.'},
    'sending': {'en': 'Sending…', 'ru': 'Отправляем…'},
    'registerSubtitle': {'en': 'A few details and the atelier is yours.', 'ru': 'Пара деталей — и ателье ваше.'},
    'registerPanelNote': {'en': 'Your data stays in your account. Add pieces, build looks, repeat.', 'ru': 'Данные остаются в вашем аккаунте. Добавляйте вещи, создавайте образы, повторяйте.'},
    'creatingAccount': {'en': 'Creating…', 'ru': 'Создаем…'},
    'termsNote': {'en': 'By continuing you agree to keep this closet kind and playful.', 'ru': 'Продолжая, вы соглашаетесь держать этот гардероб добрым и игривым.'},
    'wardrobeHeroTitle': {'en': 'Curated chaos,\nfinally sorted.', 'ru': 'Творческий хаос,\nнаконец-то собран.'},
    'wardrobeHeroSubtitle': {'en': 'Everything you own, styled into looks you will actually wear.', 'ru': 'Все ваши вещи — в образах, которые действительно хочется носить.'},
    'yourCloset': {'en': 'Your closet', 'ru': 'Ваш гардероб'},
    'pieces': {'en': 'pieces', 'ru': 'вещей'},
    'categories': {'en': 'categories', 'ru': 'категорий'},
    'styling': {'en': 'styling', 'ru': 'стилизации'},
    'stylingLooks': {'en': 'Styling looks…', 'ru': 'Подбираем образы…'},
    'newSeason': {'en': 'NEW SEASON', 'ru': 'НОВЫЙ СЕЗОН'},
    'curatedForYou': {'en': 'Curated for you, every day.', 'ru': 'Подобрано для вас каждый день.'},
    'openingCloset': {'en': 'Opening your closet…', 'ru': 'Открываем гардероб…'},
    'somethingWentWrong': {'en': 'Something went wrong', 'ru': 'Что-то пошло не так'},
    'noResultsHint': {'en': 'Try a different search or category.', 'ru': 'Попробуйте другой запрос или категорию.'},
    'yourPieces': {'en': 'Your pieces', 'ru': 'Ваши вещи'},
    'piecesCount': {'en': '{count} pieces in the atelier', 'ru': 'В ателье: {count}'},
    'addPiece': {'en': 'Add piece', 'ru': 'Добавить вещь'},
    'pieceDetails': {'en': 'The piece', 'ru': 'О вещи'},
    'pieceDetailsHint': {'en': 'Give it a name and a little context.', 'ru': 'Дайте вещи имя и немного контекста.'},
    'whereItFits': {'en': 'Where it fits', 'ru': 'Куда впишется'},
    'whereItFitsHint': {'en': 'Season and style help the atelier pair it well.', 'ru': 'Сезон и стиль помогут ателье удачно сочетать вещь.'},
    'colorsAndTexture': {'en': 'Color & texture', 'ru': 'Цвет и фактура'},
    'colorsAndTextureHint': {'en': 'The details that make a look feel intentional.', 'ru': 'Детали, которые делают образ осознанным.'},
    'finishingTouches': {'en': 'Finishing touches', 'ru': 'Последние штрихи'},
    'finishingTouchesHint': {'en': 'Tags and notes for future you.', 'ru': 'Теги и заметки для будущего себя.'},
    'photoHint': {'en': 'JPG, PNG or WEBP · up to 10 MB', 'ru': 'JPG, PNG или WEBP · до 10 МБ'},
    'changePhoto': {'en': 'Change photo', 'ru': 'Изменить фото'},
    'saving': {'en': 'Saving…', 'ru': 'Сохраняем…'},
    'addedOn': {'en': 'Added {date}', 'ru': 'Добавлено {date}'},
    'dailyEdit': {'en': 'The daily edit', 'ru': 'Ежедневный образ'},
    'recommendationsSubtitle': {'en': 'Pick a mood and let the atelier mix your pieces.', 'ru': 'Выберите настроение — ателье смешает ваши вещи.'},
    'pickYourMood': {'en': 'Pick your mood', 'ru': 'Выберите настроение'},
    'theLook': {'en': 'The look', 'ru': 'Образ'},
    'recommendationEmptyHint': {'en': 'Weather, palette and your own pieces — mixed into one look.', 'ru': 'Погода, палитра и ваши вещи — в одном образе.'},
    'yourLooks': {'en': 'Your looks', 'ru': 'Ваши образы'},
    'loadingLooks': {'en': 'Gathering your looks…', 'ru': 'Собираем ваши образы…'},
    'historyEmptyHint': {'en': 'Every look you like will live here.', 'ru': 'Каждый понравившийся образ останется здесь.'},
    'lookNumber': {'en': 'Look #{number}', 'ru': 'Образ №{number}'},
    'loadingProfile': {'en': 'Opening your profile…', 'ru': 'Открываем профиль…'},
    'yourAtelier': {'en': 'Your atelier', 'ru': 'Ваше ателье'},
    'yourAtelierHint': {'en': 'A few corners to make it feel like home.', 'ru': 'Несколько уголков, чтобы здесь стало уютно.'},
    'editProfileHint': {'en': 'Name, city and the little things.', 'ru': 'Имя, город и маленькие детали.'},
    'stylePreferencesHint': {'en': 'Your palette, moods and comfort rules.', 'ru': 'Ваша палитра, настроения и правила комфорта.'},
    'settingsHint': {'en': 'Themes, language and the vibe.', 'ru': 'Темы, язык и настроение.'},
    'logoutConfirm': {'en': 'Leaving the atelier for now?', 'ru': 'Покидаем ателье?'},
    'styleMember': {'en': 'ATELIER MEMBER', 'ru': 'УЧАСТНИК АТЕЛЬЕ'},
    'styles': {'en': 'styles', 'ru': 'стилей'},
    'colors': {'en': 'colors', 'ru': 'цветов'},
    'notSet': {'en': 'Not set', 'ru': 'Не задан'},
    'makeItYours': {'en': 'Make it yours', 'ru': 'Сделайте своим'},
    'makeItYoursHint': {'en': 'Small details make the profile feel personal.', 'ru': 'Маленькие детали делают профиль вашим.'},
    'cityWeatherHint': {'en': 'The city is used for weather-aware outfit ideas.', 'ru': 'Город используется для образов с учетом погоды.'},
    'tuneYourTaste': {'en': 'Tune your taste', 'ru': 'Настройте свой вкус'},
    'tuneYourTasteHint': {'en': 'The atelier remembers what you love — and what you avoid.', 'ru': 'Ателье запоминает, что вы любите — и чего избегаете.'},
    'preferredStylesHint': {'en': 'Choose the moods your wardrobe speaks.', 'ru': 'Выберите стили, на которых говорит ваш гардероб.'},
    'preferredColorsHint': {'en': 'Colors you reach for first.', 'ru': 'Цвета, к которым тянется рука.'},
    'defaultMoodHint': {'en': 'Used when you want a suggestion without choosing.', 'ru': 'Используется, когда хочется подсказку без выбора.'},
    'preferComfortHint': {'en': 'Prioritise ease over trends.', 'ru': 'Комфорт важнее трендов.'},
    'avoidRepetitionHint': {'en': 'Skip pieces worn in the last few days.', 'ru': 'Пропускать вещи, надетые в последние дни.'},
    'makeItFeelLikeYou': {'en': 'Make it feel like you', 'ru': 'Сделайте интерфейс своим'},
    'makeItFeelLikeYouHint': {'en': 'Seven palettes, two languages, zero judgement.', 'ru': 'Семь палитр, два языка, ноль осуждения.'},
    'appearanceHint': {'en': 'A palette for every version of you.', 'ru': 'Палитра для каждой версии себя.'},
    'languageHint': {'en': 'The atelier speaks both.', 'ru': 'Ателье говорит на двух языках.'},
    'aboutHint': {'en': 'A quiet wardrobe atelier for your everyday looks.', 'ru': 'Тихое ателье гардероба для повседневных образов.'},
    'themeLight': {'en': 'Cream', 'ru': 'Крем'},
    'themeDark': {'en': 'Midnight', 'ru': 'Полночь'},
    'themeOcean': {'en': 'Tide', 'ru': 'Прилив'},
    'themeSunset': {'en': 'Peach', 'ru': 'Персик'},
    'themeForest': {'en': 'Moss', 'ru': 'Мох'},
    'themeLavender': {'en': 'Lilac', 'ru': 'Сирень'},
    'themeRoseGold': {'en': 'Rose', 'ru': 'Роза'},

    // Plural helpers
    'pieceOne': {'en': 'piece', 'ru': 'вещь'},
    'pieceFew': {'en': 'pieces', 'ru': 'вещи'},
    'pieceMany': {'en': 'pieces', 'ru': 'вещей'},
    'categoryOne': {'en': 'category', 'ru': 'категория'},
    'categoryFew': {'en': 'categories', 'ru': 'категории'},
    'categoryMany': {'en': 'categories', 'ru': 'категорий'},
    'styleOne': {'en': 'style', 'ru': 'стиль'},
    'styleFew': {'en': 'styles', 'ru': 'стиля'},
    'styleMany': {'en': 'styles', 'ru': 'стилей'},
    'colorOne': {'en': 'color', 'ru': 'цвет'},
    'colorFew': {'en': 'colors', 'ru': 'цвета'},
    'colorMany': {'en': 'colors', 'ru': 'цветов'},

    // Photo recognition
    'photoFirstHint': {'en': 'Add a photo — the atelier will fill in the details.', 'ru': 'Добавьте фото — ателье заполнит детали.'},
    'analyzingPhoto': {'en': 'Ximilar is looking at the piece…', 'ru': 'Ximilar смотрит на вещь…'},
    'aiRecognized': {'en': 'AI recognized', 'ru': 'AI распознал'},
    'aiConfidence': {'en': 'Confidence', 'ru': 'Уверенность'},
    'aiNotFound': {'en': 'Could not recognize this photo. Fill the details manually.', 'ru': 'Не удалось распознать фото. Заполните детали вручную.'},
    'aiFillManually': {'en': 'You can change anything.', 'ru': 'Любое поле можно изменить.'},
    'aiTags': {'en': 'AI tags', 'ru': 'Теги AI'},
    'itemTshirt': {'en': 'T-shirt', 'ru': 'Футболка'},
    'itemShirt': {'en': 'Shirt', 'ru': 'Рубашка'},
    'itemBlouse': {'en': 'Blouse', 'ru': 'Блузка'},
    'itemTop': {'en': 'Top', 'ru': 'Топ'},
    'itemSweater': {'en': 'Sweater', 'ru': 'Свитер'},
    'itemHoodie': {'en': 'Hoodie', 'ru': 'Худи'},
    'itemSweatshirt': {'en': 'Sweatshirt', 'ru': 'Свитшот'},
    'itemCardigan': {'en': 'Cardigan', 'ru': 'Кардиган'},
    'itemPants': {'en': 'Trousers', 'ru': 'Брюки'},
    'itemJeans': {'en': 'Jeans', 'ru': 'Джинсы'},
    'itemShorts': {'en': 'Shorts', 'ru': 'Шорты'},
    'itemSkirt': {'en': 'Skirt', 'ru': 'Юбка'},
    'itemLeggings': {'en': 'Leggings', 'ru': 'Леггинсы'},
    'itemDress': {'en': 'Dress', 'ru': 'Платье'},
    'itemJacket': {'en': 'Jacket', 'ru': 'Куртка'},
    'itemCoat': {'en': 'Coat', 'ru': 'Пальто'},
    'itemBlazer': {'en': 'Blazer', 'ru': 'Блейзер'},
    'itemSneakers': {'en': 'Sneakers', 'ru': 'Кроссовки'},
    'itemBoots': {'en': 'Boots', 'ru': 'Ботинки'},
    'itemSandals': {'en': 'Sandals', 'ru': 'Сандалии'},
    'itemHeels': {'en': 'Heels', 'ru': 'Туфли'},
    'itemLoafers': {'en': 'Loafers', 'ru': 'Лоферы'},
    'itemBag': {'en': 'Bag', 'ru': 'Сумка'},
    'itemBackpack': {'en': 'Backpack', 'ru': 'Рюкзак'},
    'itemHat': {'en': 'Hat', 'ru': 'Головной убор'},
    'itemScarf': {'en': 'Scarf', 'ru': 'Шарф'},
    'itemBelt': {'en': 'Belt', 'ru': 'Ремень'},
    'itemSunglasses': {'en': 'Sunglasses', 'ru': 'Очки'},
    'itemWatch': {'en': 'Watch', 'ru': 'Часы'},
    'itemNecklace': {'en': 'Necklace', 'ru': 'Ожерелье'},
    'itemEarrings': {'en': 'Earrings', 'ru': 'Серьги'},
    'itemGloves': {'en': 'Gloves', 'ru': 'Перчатки'},
    'itemSocks': {'en': 'Socks', 'ru': 'Носки'},
    'itemSwimsuit': {'en': 'Swimsuit', 'ru': 'Купальник'},
    'itemUnderwear': {'en': 'Underwear', 'ru': 'Нижнее белье'},

    // Weather conditions
    'weatherClear': {'en': 'Clear sky', 'ru': 'Ясно'},
    'weatherCloudy': {'en': 'Cloudy', 'ru': 'Облачно'},
    'weatherRain': {'en': 'Rain', 'ru': 'Дождь'},
    'weatherSnow': {'en': 'Snow', 'ru': 'Снег'},
    'weatherThunderstorm': {'en': 'Thunderstorm', 'ru': 'Гроза'},
    'weatherFog': {'en': 'Fog', 'ru': 'Туман'},
    'weatherWindy': {'en': 'Windy', 'ru': 'Ветрено'},
    'weatherDrizzle': {'en': 'Drizzle', 'ru': 'Морось'},
    'weatherHail': {'en': 'Hail', 'ru': 'Град'},
    'wind': {'en': 'wind', 'ru': 'ветер'},
  };

  static String plural(String locale, int count, String one, String few, String many) {
    if (locale != 'ru') return count == 1 ? one : many;
    final mod100 = count % 100;
    if (mod100 >= 11 && mod100 <= 14) return many;
    switch (count % 10) {
      case 1:
        return one;
      case 2:
      case 3:
      case 4:
        return few;
      default:
        return many;
    }
  }

  static String get(String key, String locale) {
    final entry = _strings[key];
    if (entry == null) return key;
    return entry[locale] ?? entry['en'] ?? key;
  }
}