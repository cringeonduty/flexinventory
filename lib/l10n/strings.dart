import '../services/app_settings.dart';

class Strings {
  static AppLanguage get _lang => AppSettings.instance.language;

  static String _t(Map<AppLanguage, String> m) => m[_lang] ?? m[AppLanguage.english]!;

  static String get navHome => _t({
        AppLanguage.english: 'Home',
        AppLanguage.german: 'Start',
        AppLanguage.russian: 'Главная',
        AppLanguage.ukrainian: 'Головна',
        AppLanguage.spanish: 'Inicio',
      });

  static String get navInventory => _t({
        AppLanguage.english: 'Inventory',
        AppLanguage.german: 'Inventar',
        AppLanguage.russian: 'Инвентарь',
        AppLanguage.ukrainian: 'Інвентар',
        AppLanguage.spanish: 'Inventario',
      });

  static String get navAdd => _t({
        AppLanguage.english: 'Add',
        AppLanguage.german: 'Hinzufügen',
        AppLanguage.russian: 'Добавить',
        AppLanguage.ukrainian: 'Додати',
        AppLanguage.spanish: 'Añadir',
      });

  static String get navPurchases => _t({
        AppLanguage.english: 'Purchases',
        AppLanguage.german: 'Einkäufe',
        AppLanguage.russian: 'Закупки',
        AppLanguage.ukrainian: 'Закупівлі',
        AppLanguage.spanish: 'Compras',
      });

  static String get navHistory => _t({
        AppLanguage.english: 'History',
        AppLanguage.german: 'Verlauf',
        AppLanguage.russian: 'История',
        AppLanguage.ukrainian: 'Історія',
        AppLanguage.spanish: 'Historial',
      });

  static String get goodMorning => _t({
        AppLanguage.english: 'Good morning',
        AppLanguage.german: 'Guten Morgen',
        AppLanguage.russian: 'Доброе утро',
        AppLanguage.ukrainian: 'Доброго ранку',
        AppLanguage.spanish: 'Buenos días',
      });

  static String get goodAfternoon => _t({
        AppLanguage.english: 'Good afternoon',
        AppLanguage.german: 'Guten Tag',
        AppLanguage.russian: 'Добрый день',
        AppLanguage.ukrainian: 'Доброго дня',
        AppLanguage.spanish: 'Buenas tardes',
      });

  static String get goodEvening => _t({
        AppLanguage.english: 'Good evening',
        AppLanguage.german: 'Guten Abend',
        AppLanguage.russian: 'Добрый вечер',
        AppLanguage.ukrainian: 'Доброго вечора',
        AppLanguage.spanish: 'Buenas noches',
      });

  static String get addRecentExpenses => _t({
        AppLanguage.english: 'Add your recent expenses',
        AppLanguage.german: 'Füge deine letzten Ausgaben hinzu',
        AppLanguage.russian: 'Добавьте недавние расходы',
        AppLanguage.ukrainian: 'Додайте недавні витрати',
        AppLanguage.spanish: 'Añade tus gastos recientes',
      });

  static String get logUsage => _t({
        AppLanguage.english: 'Log usage',
        AppLanguage.german: 'Verbrauch erfassen',
        AppLanguage.russian: 'Новое списание',
        AppLanguage.ukrainian: 'Нове списання',
        AppLanguage.spanish: 'Registrar uso',
      });

  static String get stockValue => _t({
        AppLanguage.english: 'Stock value',
        AppLanguage.german: 'Lagerwert',
        AppLanguage.russian: 'Стоимость склада',
        AppLanguage.ukrainian: 'Вартість складу',
        AppLanguage.spanish: 'Valor del inventario',
      });

  static String get logsThisMonth => _t({
        AppLanguage.english: 'Logs this month',
        AppLanguage.german: 'Einträge diesen Monat',
        AppLanguage.russian: 'Списаний за месяц',
        AppLanguage.ukrainian: 'Списань за місяць',
        AppLanguage.spanish: 'Registros este mes',
      });

  static String get recentActivity => _t({
        AppLanguage.english: 'Recent activity',
        AppLanguage.german: 'Letzte Aktivität',
        AppLanguage.russian: 'Последние списания',
        AppLanguage.ukrainian: 'Останні списання',
        AppLanguage.spanish: 'Actividad reciente',
      });

  static String get inventoryEmpty => _t({
        AppLanguage.english: 'Your inventory is empty',
        AppLanguage.german: 'Dein Inventar ist leer',
        AppLanguage.russian: 'Склад пуст',
        AppLanguage.ukrainian: 'Склад порожній',
        AppLanguage.spanish: 'Tu inventario está vacío',
      });

  static String get searchHint => _t({
        AppLanguage.english: 'Search by name, tag, category, attribute',
        AppLanguage.german: 'Suche nach Name, Tag, Kategorie, Attribut',
        AppLanguage.russian: 'Поиск по названию, тегу, категории, атрибуту',
        AppLanguage.ukrainian: 'Пошук за назвою, тегом, категорією, атрибутом',
        AppLanguage.spanish: 'Buscar por nombre, etiqueta, categoría, atributo',
      });

  static String get noItemsMatch => _t({
        AppLanguage.english: 'No items match',
        AppLanguage.german: 'Keine Treffer',
        AppLanguage.russian: 'Ничего не найдено',
        AppLanguage.ukrainian: 'Нічого не знайдено',
        AppLanguage.spanish: 'No hay coincidencias',
      });

  static String get reorderCategories => _t({
        AppLanguage.english: 'Reorder categories',
        AppLanguage.german: 'Kategorien anordnen',
        AppLanguage.russian: 'Порядок категорий',
        AppLanguage.ukrainian: 'Порядок категорій',
        AppLanguage.spanish: 'Reordenar categorías',
      });

  static String get filters => _t({
        AppLanguage.english: 'Filters',
        AppLanguage.german: 'Filter',
        AppLanguage.russian: 'Фильтры',
        AppLanguage.ukrainian: 'Фільтри',
        AppLanguage.spanish: 'Filtros',
      });

  static String get needToBuy => _t({
        AppLanguage.english: 'Need to buy',
        AppLanguage.german: 'Muss gekauft werden',
        AppLanguage.russian: 'Нужно купить',
        AppLanguage.ukrainian: 'Потрібно купити',
        AppLanguage.spanish: 'Necesitas comprar',
      });

  static String get addToStock => _t({
        AppLanguage.english: 'Add to stock',
        AppLanguage.german: 'Zum Lager hinzufügen',
        AppLanguage.russian: 'Пополнить склад',
        AppLanguage.ukrainian: 'Поповнити склад',
        AppLanguage.spanish: 'Añadir al inventario',
      });

  static String get nothingToBuy => _t({
        AppLanguage.english: 'Nothing to buy right now.',
        AppLanguage.german: 'Aktuell muss nichts gekauft werden.',
        AppLanguage.russian: 'Сейчас ничего покупать не нужно.',
        AppLanguage.ukrainian: 'Зараз нічого купувати не потрібно.',
        AppLanguage.spanish: 'No hay nada que comprar ahora.',
      });

  static String get nothingUsed => _t({
        AppLanguage.english: 'Nothing used',
        AppLanguage.german: 'Nichts verwendet',
        AppLanguage.russian: 'Ничего не использовано',
        AppLanguage.ukrainian: 'Нічого не використано',
        AppLanguage.spanish: 'No se usó nada',
      });

  static String get historyEmpty => _t({
        AppLanguage.english: 'Logged usage will appear here.',
        AppLanguage.german: 'Erfasster Verbrauch erscheint hier.',
        AppLanguage.russian: 'Здесь появится история списаний.',
        AppLanguage.ukrainian: 'Тут з\'явиться історія списань.',
        AppLanguage.spanish: 'El uso registrado aparecerá aquí.',
      });

  static String get save => _t({
        AppLanguage.english: 'Save',
        AppLanguage.german: 'Speichern',
        AppLanguage.russian: 'Сохранить',
        AppLanguage.ukrainian: 'Зберегти',
        AppLanguage.spanish: 'Guardar',
      });

  static String get cancel => _t({
        AppLanguage.english: 'Cancel',
        AppLanguage.german: 'Abbrechen',
        AppLanguage.russian: 'Отмена',
        AppLanguage.ukrainian: 'Скасувати',
        AppLanguage.spanish: 'Cancelar',
      });

  static String get deleteItem => _t({
        AppLanguage.english: 'Delete item',
        AppLanguage.german: 'Artikel löschen',
        AppLanguage.russian: 'Удалить товар',
        AppLanguage.ukrainian: 'Видалити товар',
        AppLanguage.spanish: 'Eliminar artículo',
      });

  static String get repeat => _t({
        AppLanguage.english: 'Repeat',
        AppLanguage.german: 'Wiederholen',
        AppLanguage.russian: 'Повторить',
        AppLanguage.ukrainian: 'Повторити',
        AppLanguage.spanish: 'Repetir',
      });

  static String get edit => _t({
        AppLanguage.english: 'Edit',
        AppLanguage.german: 'Bearbeiten',
        AppLanguage.russian: 'Изменить',
        AppLanguage.ukrainian: 'Змінити',
        AppLanguage.spanish: 'Editar',
      });

  static String get undo => _t({
        AppLanguage.english: 'Undo',
        AppLanguage.german: 'Rückgängig',
        AppLanguage.russian: 'Отменить',
        AppLanguage.ukrainian: 'Скасувати',
        AppLanguage.spanish: 'Deshacer',
      });

  static String get settingsTitle => _t({
        AppLanguage.english: 'Settings',
        AppLanguage.german: 'Einstellungen',
        AppLanguage.russian: 'Настройки',
        AppLanguage.ukrainian: 'Налаштування',
        AppLanguage.spanish: 'Ajustes',
      });

  static String get language => _t({
        AppLanguage.english: 'Language',
        AppLanguage.german: 'Sprache',
        AppLanguage.russian: 'Язык',
        AppLanguage.ukrainian: 'Мова',
        AppLanguage.spanish: 'Idioma',
      });

  static String get appearance => _t({
        AppLanguage.english: 'Appearance',
        AppLanguage.german: 'Erscheinungsbild',
        AppLanguage.russian: 'Оформление',
        AppLanguage.ukrainian: 'Оформлення',
        AppLanguage.spanish: 'Apariencia',
      });

  static String get currency => _t({
        AppLanguage.english: 'Currency',
        AppLanguage.german: 'Währung',
        AppLanguage.russian: 'Валюта',
        AppLanguage.ukrainian: 'Валюта',
        AppLanguage.spanish: 'Moneda',
      });

  static String get unitsOfMeasurement => _t({
        AppLanguage.english: 'Units of measurement',
        AppLanguage.german: 'Maßeinheiten',
        AppLanguage.russian: 'Единицы измерения',
        AppLanguage.ukrainian: 'Одиниці виміру',
        AppLanguage.spanish: 'Unidades de medida',
      });

  static String get lowStockThreshold => _t({
        AppLanguage.english: 'Low stock threshold',
        AppLanguage.german: 'Mindestbestand',
        AppLanguage.russian: 'Низкий остаток',
        AppLanguage.ukrainian: 'Низький залишок',
        AppLanguage.spanish: 'Umbral de stock bajo',
      });

  static String get notifications => _t({
        AppLanguage.english: 'Notifications',
        AppLanguage.german: 'Benachrichtigungen',
        AppLanguage.russian: 'Уведомления',
        AppLanguage.ukrainian: 'Сповіщення',
        AppLanguage.spanish: 'Notificaciones',
      });

  static String get backup => _t({
        AppLanguage.english: 'Backup',
        AppLanguage.german: 'Sicherung',
        AppLanguage.russian: 'Резервное копирование',
        AppLanguage.ukrainian: 'Резервне копіювання',
        AppLanguage.spanish: 'Copia de seguridad',
      });

  static String get importData => _t({
        AppLanguage.english: 'Import data',
        AppLanguage.german: 'Daten importieren',
        AppLanguage.russian: 'Импорт данных',
        AppLanguage.ukrainian: 'Імпорт даних',
        AppLanguage.spanish: 'Importar datos',
      });

  static String get exportData => _t({
        AppLanguage.english: 'Export data',
        AppLanguage.german: 'Daten exportieren',
        AppLanguage.russian: 'Экспорт данных',
        AppLanguage.ukrainian: 'Експорт даних',
        AppLanguage.spanish: 'Exportar datos',
      });

  static String get helpAndSupport => _t({
        AppLanguage.english: 'Help & support',
        AppLanguage.german: 'Hilfe & Support',
        AppLanguage.russian: 'Справка и поддержка',
        AppLanguage.ukrainian: 'Довідка та підтримка',
        AppLanguage.spanish: 'Ayuda y soporte',
      });

  static String get about => _t({
        AppLanguage.english: 'About',
        AppLanguage.german: 'Über',
        AppLanguage.russian: 'О приложении',
        AppLanguage.ukrainian: 'Про застосунок',
        AppLanguage.spanish: 'Acerca de',
      });
}
