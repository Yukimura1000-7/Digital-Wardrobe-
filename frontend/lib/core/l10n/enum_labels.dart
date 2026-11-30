import 'app_strings.dart';

const Map<String, String> _enumToKey = {
  // Categories
  'Top': 'catTop',
  'Bottom': 'catBottom',
  'Shoes': 'catShoes',
  'Outerwear': 'catOuterwear',
  'Accessories': 'catAccessory',
  'Dress': 'catDress',
  'Sportswear': 'catSportswear',
  'Underwear': 'catUnderwear',
  // Seasons
  'Spring': 'seaSpring',
  'Summer': 'seaSummer',
  'Autumn': 'seaAutumn',
  'Winter': 'seaWinter',
  'AllYear': 'seaAllSeason',
  // Styles
  'Casual': 'stylCasual',
  'Formal': 'stylFormal',
  'Business': 'stylBusiness',
  'Sporty': 'stylSporty',
  'Streetwear': 'stylStreetwear',
  'Bohemian': 'stylBohemian',
  'Classic': 'stylClassic',
  'Minimalist': 'stylMinimalist',
  'Romantic': 'stylRomantic',
  'Grunge': 'stylGrunge',
  // Colors
  'Black': 'colBlack',
  'White': 'colWhite',
  'Gray': 'colGray',
  'Navy': 'colNavy',
  'Blue': 'colBlue',
  'LightBlue': 'colLightBlue',
  'Red': 'colRed',
  'Burgundy': 'colBurgundy',
  'Pink': 'colPink',
  'Orange': 'colOrange',
  'Yellow': 'colYellow',
  'Green': 'colGreen',
  'Olive': 'colOlive',
  'Brown': 'colBrown',
  'Beige': 'colBeige',
  'Purple': 'colPurple',
  'Teal': 'colTeal',
  'Coral': 'colCoral',
  'Gold': 'colGold',
  'Silver': 'colSilver',
  'Multicolor': 'colMulticolor',
  // Patterns
  'Solid': 'patSolid',
  'Striped': 'patStriped',
  'Plaid': 'patPlaid',
  'Floral': 'patFloral',
  'Polka': 'patPolka',
  'Geometric': 'patGeometric',
  'Camo': 'patCamo',
  'Animal': 'patAnimal',
  'Abstract': 'patAbstract',
  'Graphic': 'patGraphic',
  // Materials
  'Cotton': 'matCotton',
  'Polyester': 'matPolyester',
  'Wool': 'matWool',
  'Silk': 'matSilk',
  'Linen': 'matLinen',
  'Denim': 'matDenim',
  'Leather': 'matLeather',
  'Suede': 'matSuede',
  'Nylon': 'matNylon',
  'Cashmere': 'matCashmere',
  'Fleece': 'matFleece',
  'Velvet': 'matVelvet',
  'Synthetic': 'matSynthetic',
  // Moods
  'Energetic': 'moodEnergetic',
  'Relaxed': 'moodRelaxed',
  'Confident': 'moodConfident',
  'Creative': 'moodCreative',
  'Professional': 'moodProfessional',
  'Adventurous': 'moodAdventurous',
  'Cozy': 'moodCozy',
};

/// Translates API enum names (including combined [Flags] values such as
/// "Spring, Summer") to the current UI language.
String enumLabel(String? value, String locale) {
  if (value == null || value.isEmpty) return '';

  if (value.contains(',')) {
    return value
        .split(',')
        .map((part) => enumLabel(part.trim(), locale))
        .where((part) => part.isNotEmpty)
        .join(', ');
  }

  final key = _enumToKey[value];
  return key == null ? value : AppStrings.get(key, locale);
}

const Map<String, String> _itemTypeKeys = {
  't-shirt': 'itemTshirt',
  'shirt': 'itemShirt',
  'blouse': 'itemBlouse',
  'top': 'itemTop',
  'sweater': 'itemSweater',
  'hoodie': 'itemHoodie',
  'sweatshirt': 'itemSweatshirt',
  'cardigan': 'itemCardigan',
  'pants': 'itemPants',
  'trousers': 'itemPants',
  'jeans': 'itemJeans',
  'shorts': 'itemShorts',
  'skirt': 'itemSkirt',
  'leggings': 'itemLeggings',
  'dress': 'itemDress',
  'jacket': 'itemJacket',
  'coat': 'itemCoat',
  'blazer': 'itemBlazer',
  'sneakers': 'itemSneakers',
  'boots': 'itemBoots',
  'sandals': 'itemSandals',
  'heels': 'itemHeels',
  'loafers': 'itemLoafers',
  'bag': 'itemBag',
  'handbag': 'itemBag',
  'backpack': 'itemBackpack',
  'hat': 'itemHat',
  'cap': 'itemHat',
  'scarf': 'itemScarf',
  'belt': 'itemBelt',
  'sunglasses': 'itemSunglasses',
  'watch': 'itemWatch',
  'necklace': 'itemNecklace',
  'earrings': 'itemEarrings',
  'gloves': 'itemGloves',
  'socks': 'itemSocks',
  'swimsuit': 'itemSwimsuit',
  'underwear': 'itemUnderwear',
};

/// Human-friendly label for the item noun detected by Ximilar.
String itemTypeLabel(String? itemType, String locale) {
  if (itemType == null || itemType.isEmpty) return '';
  final normalized = itemType.toLowerCase().trim();
  final key = _itemTypeKeys[normalized];
  if (key != null) return AppStrings.get(key, locale);
  return normalized;
}


const Map<String, String> _weatherKeys = {
  'Clear': 'weatherClear',
  'Cloudy': 'weatherCloudy',
  'Rain': 'weatherRain',
  'Snow': 'weatherSnow',
  'Thunderstorm': 'weatherThunderstorm',
  'Fog': 'weatherFog',
  'Windy': 'weatherWindy',
  'Drizzle': 'weatherDrizzle',
  'Hail': 'weatherHail',
};

String weatherConditionLabel(String condition, String locale) {
  final key = _weatherKeys[condition];
  return key == null ? condition : AppStrings.get(key, locale);
}
