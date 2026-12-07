class PropheticHabit {
  const PropheticHabit({
    required this.id,
    required this.order,
    required this.title,
    required this.timingLabel,
    required this.summary,
    required this.howToPerform,
    required this.hadithQuote,
    required this.hadithSource,
  });

  final String id;
  final int order;
  final String title;
  final String timingLabel;
  final String summary;
  final String howToPerform;
  final String hadithQuote;
  final String hadithSource;
}

class SunnahPack {
  const SunnahPack({
    required this.id,
    required this.order,
    required this.title,
    required this.subtitle,
    required this.habits,
  });

  final String id;
  final int order;
  final String title;
  final String subtitle;
  final List<PropheticHabit> habits;
}

class PropheticHabitsCatalog {
  const PropheticHabitsCatalog._();

  static const List<SunnahPack> packs = [
    SunnahPack(
      id: 'pack_around_salah',
      order: 1,
      title: 'Around Salah',
      subtitle: 'Before, during, and right after prayer',
      habits: [
        PropheticHabit(
          id: 'habit_miswak',
          order: 1,
          title: 'Miswak Before Salah',
          timingLabel: 'Before every prayer',
          summary:
              'Purify the mouth before standing in front of Allah for prayer.',
          howToPerform:
              'Use a miswak (or clean brush) right before making wudu or before starting each prayer.',
          hadithQuote:
              'Were it not that I might overburden my ummah, I would have commanded them to use the siwak before every prayer.',
          hadithSource: 'Sahih al-Bukhari 887 · Sahih Muslim 252',
        ),
        PropheticHabit(
          id: 'habit_fajr_sunnah',
          order: 2,
          title: 'Two Sunnah Before Fajr',
          timingLabel: 'Before Fajr Fard',
          summary:
              'Guard the two light rak\'ahs before Fajr that outweigh the world and everything in it.',
          howToPerform:
              'Pray two brief rak\'ahs after Fajr enters and before the Fajr Fard prayer, reciting Al-Kafirun and Al-Ikhlas.',
          hadithQuote:
              'The two rak\'ahs of Fajr are better than the world and all that is in it.',
          hadithSource: 'Sahih Muslim 725',
        ),
        PropheticHabit(
          id: 'habit_wudu_dua',
          order: 3,
          title: 'Shahadah After Wudu',
          timingLabel: 'Right after finishing wudu',
          summary:
              'Raise your gaze and testify to Allah\'s oneness when completing ablution.',
          howToPerform:
              'Right after completing wudu, say: Ash-hadu alla ilaha illallahu wahdahu la sharika lah, wa ash-hadu anna Muhammadan \'abduhu wa rasuluh.',
          hadithQuote:
              'Whoever performs wudu well and then says the Shahadah, the eight gates of Paradise are opened for him to enter whichever he wills.',
          hadithSource: 'Sahih Muslim 234',
        ),
        PropheticHabit(
          id: 'habit_azan_reply',
          order: 4,
          title: 'Repeat After the Adhan',
          timingLabel: 'When hearing the Adhan',
          summary:
              'Pause what you are doing to echo the caller and send salawat upon the Prophet ﷺ.',
          howToPerform:
              'Repeat each phrase of the Adhan quietly (saying La hawla wa la quwwata illa billah at Hayya \'alas-Salah), then send salawat and recite the Adhan dua.',
          hadithQuote:
              'When you hear the mu\'adhdhin, repeat what he says, then invoke blessings upon me.',
          hadithSource: 'Sahih Muslim 384',
        ),
        PropheticHabit(
          id: 'habit_masjid_right',
          order: 5,
          title: 'Right Foot Entering Masjid',
          timingLabel: 'Entering any masjid',
          summary:
              'Step into the house of Allah with your right foot and ask for His gates of mercy.',
          howToPerform:
              'Step over the threshold with your right foot first and say: Allahumma-ftah li abwaba rahmatik (O Allah, open for me the gates of Your mercy).',
          hadithQuote:
              'When any one of you enters the mosque, let him say: O Allah, open for me the gates of Your mercy.',
          hadithSource: 'Sahih Muslim 713',
        ),
        PropheticHabit(
          id: 'habit_duha',
          order: 6,
          title: 'Two Rak\'ahs of Duha',
          timingLabel: 'Mid-morning after sunrise',
          summary:
              'Give charity for every joint in your body through two serene mid-morning rak\'ahs.',
          howToPerform:
              'About 15–20 minutes after sunrise until just before Dhuhr, pray two rak\'ahs of Duha with calm recitation.',
          hadithQuote:
              'In the morning, charity is due from every joint of the body... and two rak\'ahs offered in the forenoon (Duha) suffice for that.',
          hadithSource: 'Sahih Muslim 720',
        ),
        PropheticHabit(
          id: 'habit_ayat_kursi',
          order: 7,
          title: 'Ayat al-Kursi After Salah',
          timingLabel: 'After every Fard prayer',
          summary:
              'Recite the greatest verse of the Qur\'an immediately after every obligatory prayer.',
          howToPerform:
              'After saying salam at the end of each Fard prayer, recite Ayat al-Kursi (Surah Al-Baqarah 2:255) once before standing up.',
          hadithQuote:
              'Whoever recites Ayat al-Kursi after every obligatory prayer, nothing prevents him from entering Paradise except death.',
          hadithSource: 'An-Nasa\'i al-Kubra 9928 · Sahih',
        ),
        PropheticHabit(
          id: 'habit_tasbih_fatimah',
          order: 8,
          title: '33-33-34 Tasbih After Salah',
          timingLabel: 'After Fard prayer',
          summary:
              'Count SubhanAllah, Alhamdulillah, and Allahu Akbar on your right hand after prayer.',
          howToPerform:
              'After Fard salah, say SubhanAllah 33 times, Alhamdulillah 33 times, Allahu Akbar 33 times, and complete the 100th with La ilaha illallah wahdahu la sharika lah...',
          hadithQuote:
              'Whoever glorifies Allah 33 times, praises Him 33 times, magnifies Him 33 times, and completes 100 with Tahlil will have his sins forgiven even if like sea foam.',
          hadithSource: 'Sahih Muslim 597',
        ),
        PropheticHabit(
          id: 'habit_sunnah_home',
          order: 9,
          title: 'Sunnah Prayers at Home',
          timingLabel: 'Voluntary prayers at home',
          summary:
              'Bring light and barakah into your living space by praying voluntary Sunnahs at home.',
          howToPerform:
              'Whenever possible, pray your non-obligatory Sunnah and Nawafil prayers at home rather than turning your home into a place devoid of prayer.',
          hadithQuote:
              'Observe some of your prayers in your houses and do not make them like graves.',
          hadithSource: 'Sahih al-Bukhari 432 · Sahih Muslim 777',
        ),
      ],
    ),
    SunnahPack(
      id: 'pack_daily_manners',
      order: 2,
      title: 'Daily Manners & Home',
      subtitle: 'Food, greeting, entering home, and speech',
      habits: [
        PropheticHabit(
          id: 'habit_drink_three_sips',
          order: 10,
          title: 'Drink Seated in Three Sips',
          timingLabel: 'Every time you drink water',
          summary:
              'Slow down when drinking water—sit, say Bismillah, take three calm breaths outside the cup, and praise Allah.',
          howToPerform:
              'Sit down, say Bismillah, drink in three separate sips (breathing outside the vessel), and end with Alhamdulillah.',
          hadithQuote:
              'The Prophet ﷺ used to breathe three times while drinking and said: It is more thirst-quenching, healthier, and more wholesome.',
          hadithSource: 'Sahih Muslim 2028',
        ),
        PropheticHabit(
          id: 'habit_salam_first',
          order: 11,
          title: 'Give Salam Before Entering',
          timingLabel: 'Entering home or greeting first',
          summary:
              'Be the first to offer As-Salamu \'Alaykum to family, friends, and even when entering an empty home.',
          howToPerform:
              'Greet your household with As-Salamu \'Alaykum as you enter, and initiate the salam before others do.',
          hadithQuote:
              'The person closest to Allah is the one who is first to give the greeting of salam.',
          hadithSource: 'Sunan Abi Dawud 5197 · Sahih',
        ),
        PropheticHabit(
          id: 'habit_bismillah_eat',
          order: 12,
          title: 'Bismillah & Right Hand',
          timingLabel: 'Before every meal or snack',
          summary:
              'Remember Allah before eating, eat with your right hand, and eat from what is nearest to you.',
          howToPerform:
              'Before taking your first bite, say Bismillah aloud, use your right hand, and eat from the side of the dish closest to you.',
          hadithQuote:
              'O young boy, mention the name of Allah, eat with your right hand, and eat from what is directly in front of you.',
          hadithSource: 'Sahih al-Bukhari 5376 · Sahih Muslim 2022',
        ),
        PropheticHabit(
          id: 'habit_lick_fingers',
          order: 13,
          title: 'Clean the Plate & Fingers',
          timingLabel: 'At the end of a meal',
          summary:
              'Honor the food Allah provided by leaving no waste on your plate or fingers.',
          howToPerform:
              'Finish every morsel from your dish and clean your fingers before washing your hands, thanking Allah for the provision.',
          hadithQuote:
              'Indeed you do not know in which portion of your food the blessing (barakah) lies.',
          hadithSource: 'Sahih Muslim 2033',
        ),
        PropheticHabit(
          id: 'habit_alhamdulillah_sneeze',
          order: 14,
          title: 'Praise Allah When Sneezing',
          timingLabel: 'Whenever you or someone sneezes',
          summary:
              'Turn a simple sneeze into an exchange of mercy and dua between believers.',
          howToPerform:
              'When you sneeze, say Alhamdulillah. When you hear a Muslim say Alhamdulillah after sneezing, reply Yarhamukallah.',
          hadithQuote:
              'When one of you sneezes, let him say Alhamdulillah, and let his brother say to him Yarhamukallah.',
          hadithSource: 'Sahih al-Bukhari 6224',
        ),
        PropheticHabit(
          id: 'habit_dua_leaving_home',
          order: 15,
          title: 'Bismillah Leaving Home',
          timingLabel: 'Stepping out of your door',
          summary:
              'Place your trust in Allah as you leave home so you are guided, sufficed, and protected.',
          howToPerform:
              'As you step out, say: Bismillahi tawakkaltu \'alallahi, wa la hawla wa la quwwata illa billah.',
          hadithQuote:
              'It will be said to him: You are guided, you are sufficed, and you are protected, and the devils will step aside from him.',
          hadithSource: 'Sunan Abi Dawud 5095 · At-Tirmidhi 3426',
        ),
        PropheticHabit(
          id: 'habit_shoe_right_first',
          order: 16,
          title: 'Right Shoe First',
          timingLabel: 'Putting on & removing shoes',
          summary:
              'Honor the Prophetic etiquette of beginning with the right when putting shoes on and the left when taking them off.',
          howToPerform:
              'Put your right shoe on first, then the left. When removing them, take the left shoe off first, then the right.',
          hadithQuote:
              'When any one of you puts on sandals, let him start with the right, and when he takes them off, let him start with the left.',
          hadithSource: 'Sahih al-Bukhari 5856 · Sahih Muslim 2097',
        ),
        PropheticHabit(
          id: 'habit_visit_sick',
          order: 17,
          title: 'Check on Someone Unwell',
          timingLabel: 'Any day of the week',
          summary:
              'Visit, message, or call someone who is ill and make a gentle dua for their healing.',
          howToPerform:
              'Reach out to a sick family member, neighbor, or friend, offer comforting words, and say: La ba\'sa tahurun in sha\'Allah.',
          hadithQuote:
              'Whoever visits a sick person is walking in the harvest of Paradise until he returns.',
          hadithSource: 'Sahih Muslim 2568',
        ),
        PropheticHabit(
          id: 'habit_smile_sadaqah',
          order: 18,
          title: 'Meet Others With a Smile',
          timingLabel: 'Every interaction today',
          summary:
              'Warm the hearts of those around you—a sincere smile is recorded as charity.',
          howToPerform:
              'Make a conscious effort to greet your family, coworkers, and fellow Muslims with a gentle, welcoming smile.',
          hadithQuote:
              'Your smiling in the face of your brother is charity (sadaqah).',
          hadithSource: 'Jami\' at-Tirmidhi 1956 · Sahih',
        ),
      ],
    ),
    SunnahPack(
      id: 'pack_night_friday',
      order: 3,
      title: 'Night & Friday',
      subtitle: 'Evenings, sleep, and the blessed day of Jumu\'ah',
      habits: [
        PropheticHabit(
          id: 'habit_witr',
          order: 19,
          title: 'Seal the Night With Witr',
          timingLabel: 'Before sleeping (or Tahajjud)',
          summary:
              'Never let a night pass without making Witr the odd-numbered seal of your prayers.',
          howToPerform:
              'Before going to sleep (or at the end of night prayer), pray 1 or 3 rak\'ahs of Witr.',
          hadithQuote:
              'Make Witr the last of your prayers at night.',
          hadithSource: 'Sahih al-Bukhari 998 · Sahih Muslim 751',
        ),
        PropheticHabit(
          id: 'habit_baqarah_last2',
          order: 20,
          title: 'Last Two Verses of Al-Baqarah',
          timingLabel: 'Every night before sleep',
          summary:
              'Recite verses 285–286 of Surah Al-Baqarah at night as spiritual sufficiency and protection.',
          howToPerform:
              'Before lying down to sleep, recite Amanar-Rasulu... (Al-Baqarah 2:285–286) once with reflection.',
          hadithQuote:
              'Whoever recites the last two verses of Surah al-Baqarah at night, those two verses will be sufficient for him.',
          hadithSource: 'Sahih al-Bukhari 5009 · Sahih Muslim 808',
        ),
        PropheticHabit(
          id: 'habit_dust_bed',
          order: 21,
          title: 'Dust Bed & Sleep on Right Side',
          timingLabel: 'Right when getting into bed',
          summary:
              'Dust off your bedding with the name of Allah and lie down on your right side.',
          howToPerform:
              'Brush your bed sheet three times while saying Bismillah, then lie on your right side with your right hand under your cheek and say Bismika Allahumma amutu wa ahya.',
          hadithQuote:
              'When any of you goes to bed, let him dust off his bed with the edge of his garment, for he does not know what came onto it after him.',
          hadithSource: 'Sahih al-Bukhari 6320 · Sahih Muslim 2714',
        ),
        PropheticHabit(
          id: 'habit_wudu_before_sleep',
          order: 22,
          title: 'Sleep in a State of Wudu',
          timingLabel: 'Before going to sleep',
          summary:
              'End your day purified with wudu just as you do for prayer.',
          howToPerform:
              'Make fresh wudu right before getting into bed, even if you are tired, so your night is spent in ritual purity.',
          hadithQuote:
              'When you go to your bed, perform wudu like that for prayer, then lie down on your right side.',
          hadithSource: 'Sahih al-Bukhari 247 · Sahih Muslim 2710',
        ),
        PropheticHabit(
          id: 'habit_three_quls_sleep',
          order: 23,
          title: 'Three Quls & Blow Into Hands',
          timingLabel: 'In bed before sleeping',
          summary:
              'Cup your palms, recite Al-Ikhlas, Al-Falaq, and An-Nas, and wipe over your body three times.',
          howToPerform:
              'Cup both hands together, blow gently into them, recite Surahs 112, 113, and 114, and wipe over your head, face, and front of your body. Repeat three times.',
          hadithQuote:
              'Every night when the Prophet ﷺ went to bed, he would cup his palms, blow into them, recite Qul Huwa Allahu Ahad, Al-Falaq, and An-Nas, and wipe his body three times.',
          hadithSource: 'Sahih al-Bukhari 5017',
        ),
        PropheticHabit(
          id: 'habit_kahf',
          order: 24,
          title: 'Surah Al-Kahf on Friday',
          timingLabel: 'Thursday Maghrib to Friday Maghrib',
          summary:
              'Illuminate your week from one Friday to the next with Surah Al-Kahf.',
          howToPerform:
              'Read or listen attentively to Surah Al-Kahf on Friday (in one sitting or split across the day before Maghrib).',
          hadithQuote:
              'Whoever recites Surah al-Kahf on Friday, a light will shine for him between the two Fridays.',
          hadithSource: 'Al-Mustadrak al-Hakim 3392 · Sahih',
        ),
        PropheticHabit(
          id: 'habit_friday_ghusl',
          order: 25,
          title: 'Friday Ghusl & Clean Clothes',
          timingLabel: 'Friday morning before Jumu\'ah',
          summary:
              'Honor the weekly Eid of Muslims by taking ghusl, wearing clean clothes, and using fragrance.',
          howToPerform:
              'Take a full ghusl on Friday before Jumu\'ah, wear your cleanest clothes, apply pleasant scent (for men), and walk calmly to prayer.',
          hadithQuote:
              'Taking a bath (ghusl) on Friday is incumbent upon every adult, as is using the siwak and applying some perfume if available.',
          hadithSource: 'Sahih al-Bukhari 880 · Sahih Muslim 846',
        ),
        PropheticHabit(
          id: 'habit_friday_salawat',
          order: 26,
          title: 'Abundant Salawat on Friday',
          timingLabel: 'Throughout Friday',
          summary:
              'Send abundant blessings upon the Prophet ﷺ throughout Friday and Friday night.',
          howToPerform:
              'Set a quiet rhythm during commutes or breaks on Friday to recite Allahumma salli \'ala Muhammad wa \'ala ali Muhammad.',
          hadithQuote:
              'Increase your supplications for blessings upon me on Friday, for your blessings are presented to me.',
          hadithSource: 'Sunan Abi Dawud 1047 · Sahih',
        ),
        PropheticHabit(
          id: 'habit_friday_asr_dua',
          order: 27,
          title: 'Hour of Acceptance Before Maghrib',
          timingLabel: 'Last hour before Friday Maghrib',
          summary:
              'Catch the hidden hour on Friday afternoon when sincere dua is answered.',
          howToPerform:
              'In the final 30–60 minutes before Maghrib on Friday, sit facing Qiblah, praise Allah, send salawat, and pour your heart out in dua.',
          hadithQuote:
              'Friday has twelve hours, in which there is one hour when no Muslim asks Allah for anything except that He gives it to him; seek it in the last hour after Asr.',
          hadithSource: 'Sunan Abi Dawud 1048 · An-Nasa\'i 1389',
        ),
      ],
    ),
  ];

  static List<PropheticHabit> get habits => [
        for (final pack in packs) ...pack.habits,
      ];

  static PropheticHabit? byId(String id) {
    for (final habit in habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  static SunnahPack packForHabit(String habitId) {
    for (final pack in packs) {
      if (pack.habits.any((h) => h.id == habitId)) {
        return pack;
      }
    }
    return packs.first;
  }

  static SunnahPack packById(String? packId) {
    for (final pack in packs) {
      if (pack.id == packId) return pack;
    }
    return packs.first;
  }

  /// Picks **one** Sunnah for today's daily reminder:
  /// 1. Any currently Open Sunnah (unlocked, not yet performed) so the user
  ///    finishes what they started.
  /// 2. On Fridays, Surah Al-Kahf if not yet performed.
  /// 3. Next un-revived Sunnah in catalog order, cycling deterministically by day.
  static PropheticHabit pickDailySunnah({
    required Set<String> unlockedIds,
    required Set<String> performedIds,
    required DateTime now,
    Set<String> routineIds = const {},
  }) {
    final all = habits;
    final doneIds = {...performedIds, ...routineIds};

    for (final habit in all) {
      if (unlockedIds.contains(habit.id) && !doneIds.contains(habit.id)) {
        return habit;
      }
    }

    if (now.weekday == DateTime.friday && !doneIds.contains('habit_kahf')) {
      final kahf = byId('habit_kahf');
      if (kahf != null) return kahf;
    }

    final unrevived =
        all.where((h) => !doneIds.contains(h.id)).toList(growable: false);
    if (unrevived.isNotEmpty) {
      final daySeed = now.year * 366 + now.month * 31 + now.day;
      return unrevived[daySeed % unrevived.length];
    }

    final daySeed = now.year * 366 + now.month * 31 + now.day;
    return all[daySeed % all.length];
  }
}
