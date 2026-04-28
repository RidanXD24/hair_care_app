// aura_hair_products.dart
// AuraHair — Curated Product Database
// Optimised for Dyson Airwrap / Airstrait routines

class Product {
  final String id;
  final String category;
  final String name;
  final String brand;
  final String tip;
  final String description;
  final String auraTip;
  final String priceTier; // '$', '$$', '$$$'
  final List<String> suitableFor; // 'Straight', 'Wavy', 'Curly', 'All'
  final String imagePath; // مسار الصورة

  const Product({
    required this.id,
    required this.category,
    required this.name,
    required this.brand,
    required this.tip,
    String? description,
    String? auraTip,
    required this.priceTier,
    required this.suitableFor,
    required this.imagePath,
  })  : description = description ?? tip,
        auraTip = auraTip ?? tip;
}

class AuraHairProducts {
  static List<Product> get curatedProducts => [

    // ─────────────────────────────────────────
    // SHAMPOOS — Straight (3)
    // ─────────────────────────────────────────

    Product(
      id: 'sham_str_001',
      category: 'Shampoo',
      name: 'Bain Satin 1 Nutritive Shampoo',
      brand: 'Kérastase',
      tip: 'Work into a lather with lukewarm water before using your Airwrap — clean, product-free hair grips the barrel faster for a sleeker, longer-lasting blowout.',
      priceTier: '\$\$\$',
      suitableFor: ['Straight'],
      imagePath: 'assets/images/kerastase_bain_satin_shampoo.png',
    ),

    Product(
      id: 'sham_str_002',
      category: 'Shampoo',
      name: 'Après Shampoo Solid Bar',
      brand: 'Lush',
      tip: 'Lather this solid bar directly onto wet hair; its lightweight formula rinses completely clean, leaving no residue that could weigh straight hair flat under Airwrap airflow.',
      priceTier: '\$',
      suitableFor: ['Straight'],
      imagePath: 'assets/images/lush_apres_shampoo.png',
    ),

    Product(
      id: 'sham_str_003',
      category: 'Shampoo',
      name: 'Daily Frequent Use Shampoo',
      brand: 'Milk Shake',
      tip: 'Use daily if needed — the ultra-gentle milk protein formula keeps straight hair balanced without stripping the natural oils your Airstrait relies on for smooth gliding.',
      priceTier: '\$\$',
      suitableFor: ['Straight'],
      imagePath: 'assets/images/milkshake_daily_shampoo.png',
    ),

    // ─────────────────────────────────────────
    // SHAMPOOS — Wavy (3)
    // ─────────────────────────────────────────

    Product(
      id: 'sham_wav_001',
      category: 'Shampoo',
      name: 'Bain Hydra-Fortifiant Shampoo',
      brand: 'Kérastase',
      tip: 'Alternate with a co-wash weekly; a clean scalp creates the ideal foundation for Airwrap diffusing, letting your waves form evenly without scalp buildup disrupting airflow.',
      priceTier: '\$\$\$',
      suitableFor: ['Wavy'],
      imagePath: 'assets/images/kerastase_hydra_fortifiant_shampoo.png',
    ),

    Product(
      id: 'sham_wav_002',
      category: 'Shampoo',
      name: 'Honey I Washed My Hair Shampoo Bar',
      brand: 'Lush',
      tip: 'The honey and propolis complex adds just enough slip for wavy hair to detangle in the shower — reducing pre-Airwrap brushing and keeping your wave pattern intact.',
      priceTier: '\$',
      suitableFor: ['Wavy'],
      imagePath: 'assets/images/lush_honey_shampoo.png',
    ),

    Product(
      id: 'sham_wav_003',
      category: 'Shampoo',
      name: 'Integrity Nourishing Shampoo',
      brand: 'Milk Shake',
      tip: 'Quinoa proteins in this formula strengthen the mid-lengths — key for wavy hair that undergoes repeated Airwrap barrel-styling, which adds cumulative tension to the strand.',
      priceTier: '\$\$',
      suitableFor: ['Wavy'],
      imagePath: 'assets/images/milkshake_integrity_shampoo.png',
    ),

    // ─────────────────────────────────────────
    // SHAMPOOS — Curly (3)
    // ─────────────────────────────────────────

    Product(
      id: 'sham_cur_001',
      category: 'Shampoo',
      name: 'Curl Manifesto Bain Hydratation Douceur',
      brand: 'Kérastase',
      tip: 'Shampoo with your head upright to avoid disturbing the curl pattern; rinsing with cool water after seals the cuticle before you diffuse with your Airwrap.',
      priceTier: '\$\$\$',
      suitableFor: ['Curly'],
      imagePath: 'assets/images/kerastase_curl_manifesto_shampoo.png',
    ),

    Product(
      id: 'sham_cur_002',
      category: 'Shampoo',
      name: 'Trichomania Creamy Coconut Shampoo',
      brand: 'Lush',
      tip: 'This creamy co-wash cleanser preserves curl integrity — apply on soaking-wet hair and scrunch upward to prevent elongating your curl before the Airwrap diffuser finishes the job.',
      priceTier: '\$',
      suitableFor: ['Curly'],
      imagePath: 'assets/images/lush_trichomania_shampoo.png',
    ),

    Product(
      id: 'sham_cur_003',
      category: 'Shampoo',
      name: 'Incredible Milk Shampoo Delicate',
      brand: 'Milk Shake',
      tip: 'The sulfate-free formula retains natural curl moisture, which means your Airwrap diffuser needs less heat to achieve definition — always start on the lowest Dyson heat setting.',
      priceTier: '\$\$',
      suitableFor: ['Curly'],
      imagePath: 'assets/images/milkshake_incredible_shampoo.png',
    ),

    // ─────────────────────────────────────────
    // CONDITIONERS — Straight (2)
    // ─────────────────────────────────────────

    Product(
      id: 'cond_str_001',
      category: 'Conditioner',
      name: 'Fondant Magistral Conditioner',
      brand: 'Kérastase',
      tip: 'Apply mid-length to ends only and rinse after 2 minutes — over-conditioning straight hair creates too much slip for the Airwrap barrels to grip cleanly.',
      priceTier: '\$\$\$',
      suitableFor: ['Straight'],
      imagePath: 'assets/images/kerastase_fondant_magistral_conditioner.png',
    ),

    Product(
      id: 'cond_str_002',
      category: 'Conditioner',
      name: 'Après Conditioner Bar',
      brand: 'Lush',
      tip: 'Melt a small amount between palms and smooth from ear to tip — this lightweight bar rinses out completely, leaving straight hair with the right amount of natural texture for Airstrait plates to work with.',
      priceTier: '\$',
      suitableFor: ['Straight'],
      imagePath: 'assets/images/lush_apres_conditioner.png',
    ),

    // ─────────────────────────────────────────
    // CONDITIONERS — Wavy (2)
    // ─────────────────────────────────────────

    Product(
      id: 'cond_wav_001',
      category: 'Conditioner',
      name: 'Chroma Absolu Fondant Soin Éclat',
      brand: 'Kérastase',
      tip: 'Leave on for 3–5 minutes to boost elasticity — a more elastic wave strand bounces back better after Airwrap barrel heat, giving you bouncier, longer-lasting waves.',
      priceTier: '\$\$\$',
      suitableFor: ['Wavy'],
      imagePath: 'assets/images/kerastase_chroma_absolu_conditioner.png',
    ),

    Product(
      id: 'cond_wav_002',
      category: 'Conditioner',
      name: 'Vegan Hair Conditioner Moisturising',
      brand: 'Yves Rocher',
      tip: 'A budget-friendly option with aloe vera and plant glycerin that detangles wavy hair without weighing it down — towel-blot and proceed directly to Airwrap diffusing for best results.',
      priceTier: '\$',
      suitableFor: ['Wavy'],
      imagePath: 'assets/images/yves_rocher_vegan_conditioner.png',
    ),

    // ─────────────────────────────────────────
    // CONDITIONERS — Curly (2)
    // ─────────────────────────────────────────

    Product(
      id: 'cond_cur_001',
      category: 'Conditioner',
      name: 'Curl Manifesto Fondant Hydratation Essentielle',
      brand: 'Kérastase',
      tip: 'Use the "squish to condish" method — fill hair with conditioner and scrunch with water to work it deep into the curl pattern before rinsing. This maximises clumping when you diffuse with the Airwrap.',
      priceTier: '\$\$\$',
      suitableFor: ['Curly'],
      imagePath: 'assets/images/kerastase_curl_manifesto_conditioner.png',
    ),

    Product(
      id: 'cond_cur_002',
      category: 'Conditioner',
      name: 'Botanical Hair Conditioner Curl Defining',
      brand: 'Yves Rocher',
      tip: 'The castor oil and shea butter blend provides intense slip for finger-detangling tight curls — detangle before stepping out of the shower so you never need to disrupt curl clumps later.',
      priceTier: '\$',
      suitableFor: ['Curly'],
      imagePath: 'assets/images/yves_rocher_botanical_conditioner.png',
    ),

    // ─────────────────────────────────────────
    // SCALP SERUMS (2)
    // ─────────────────────────────────────────

    Product(
      id: 'serum_scl_001',
      category: 'Scalp Serum',
      name: 'Salicylic Acid 2% Solution',
      brand: 'The Ordinary',
      tip: 'Apply to the scalp the night before wash day to dissolve flake-causing buildup. By shampoo day your scalp is balanced and your Airwrap diffusing session won\'t be undermined by excess sebum or flakes.',
      priceTier: '\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/ordinary_salicylic_acid_serum.png',
    ),

    Product(
      id: 'serum_scl_002',
      category: 'Scalp Serum',
      name: 'Multi-Peptide Serum for Hair Density',
      brand: 'The Ordinary',
      tip: 'Massage into the scalp on non-wash days with fingertips — the stimulation boosts micro-circulation. Avoid applying directly before Airwrap use as warmth can break down peptide bonds; always apply to a completely dry scalp.',
      priceTier: '\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/ordinary_multi_peptide_serum.png',
    ),

    // ─────────────────────────────────────────
    // HAIR OILS — All hair types (3)
    // ─────────────────────────────────────────

    Product(
      id: 'oil_all_001',
      category: 'Hair Oil',
      name: 'Honey Infused Hair Oil',
      brand: 'Gisou',
      tip: 'Apply 2–3 drops to dry hair as a finishing oil after your Airwrap routine — never before, as oil on the barrel can cause steam and affect the electromagnetic motor readings. Focus on ends only.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/gisou_honey_hair_oil.png',
    ),

    Product(
      id: 'oil_all_002',
      category: 'Hair Oil',
      name: 'HoliRoots Pre-Wash Hair Oil',
      brand: 'Fable & Mane',
      tip: 'Apply this Ayurvedic root oil 30 minutes before washing as a pre-shampoo treatment. It forms a protective layer on the cortex that reduces the heat-transfer impact of Airwrap and Airstrait styling.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/fable_mane_holiroots_oil.png',
    ),

    Product(
      id: 'oil_all_003',
      category: 'Hair Oil',
      name: 'Elixir Ultime Original Hair Oil',
      brand: 'Kérastase',
      tip: 'A few drops blended into damp hair pre-styling adds heat-resistant lipid coating. This is one of the few oils safe to use before heat styling — its molecular weight is high enough to sit on the cuticle rather than penetrating and volatilising under the Dyson\'s airflow.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/kerastase_elixir_ultime_oil.png',
    ),

    // ─────────────────────────────────────────
    // HEAT PROTECTION (2)
    // ─────────────────────────────────────────

    Product(
      id: 'heat_001',
      category: 'Heat Protection',
      name: 'Nectar Thermique Blow-Dry Primer',
      brand: 'Kérastase',
      tip: 'Spray onto towel-dried hair and comb through before attaching your Airwrap barrel — this milk formula creates an even thermal shield rated to 230 °C, exceeding the Dyson\'s maximum output.',
      priceTier: '\$\$\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/kerastase_nectar_thermique.png',
    ),

    Product(
      id: 'heat_002',
      category: 'Heat Protection',
      name: 'Curl Manifesto Crème de Jour Fondamentale',
      brand: 'Kérastase',
      tip: 'Double duty as both a curl cream and heat shield — smooth through curl sections before diffusing with your Airwrap. The frizz-barrier polymer activates with heat, not despite it.',
      priceTier: '\$\$\$',
      suitableFor: ['Curly', 'Wavy'],
      imagePath: 'assets/images/kerastase_curl_manifesto_creme.png',
    ),

    // ─────────────────────────────────────────
    // MOUSSE (2)
    // ─────────────────────────────────────────

    Product(
      id: 'mousse_001',
      category: 'Mousse',
      name: 'Couture Mousse Volume',
      brand: 'Kérastase',
      tip: 'Dispense a golf-ball-sized amount onto damp hair and rake through before attaching the Airwrap volumising brush — the light-hold foam gives your roots lift without loading the hair shaft with weight that would counteract Dyson airflow.',
      priceTier: '\$\$\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/kerastase_couture_mousse.png',
    ),

    Product(
      id: 'mousse_002',
      category: 'Mousse',
      name: 'Curl Manifesto Mousse Définition Essentielle',
      brand: 'Kérastase',
      tip: 'Scrunch through soaking-wet curls section by section before diffusing — the cast this mousse creates protects curl shape during the Airwrap\'s airflow phase; scrunch out the crunch once completely cool for soft, defined results.',
      priceTier: '\$\$\$',
      suitableFor: ['Curly', 'Wavy'],
      imagePath: 'assets/images/kerastase_curl_manifesto_mousse.png',
    ),

    // ─────────────────────────────────────────
    // GEL (2)
    // ─────────────────────────────────────────

    Product(
      id: 'gel_001',
      category: 'Gel',
      name: 'L.A. Hold Styling Gel',
      brand: 'Giovanni',
      tip: 'Extreme holding power infused with natural surface enhancers for a brilliant shine. Locks in the smoothing effect.',
      priceTier: '\$',
      suitableFor: ['Straight', 'Wavy', 'Curly'],
      imagePath: 'assets/images/giovanni_la_hold_gel.png',
    ),

    Product(
      id: 'gel_002',
      category: 'Gel',
      name: 'Flaxseed Styling Gel',
      brand: 'Milk Shake',
      tip: 'Rake through wet curly hair from roots to ends and "plop" with a microfibre towel for 15 minutes before Airwrap diffusing — the natural flaxseed polymers flex with the curl rather than cracking, eliminating the need to disturb curls mid-dry.',
      priceTier: '\$\$',
      suitableFor: ['Curly'],
      imagePath: 'assets/images/milkshake_flaxseed_gel.png',
    ),

    // ─────────────────────────────────────────
    // NEW LUXURY ADDITIONS
    // ─────────────────────────────────────────

    Product(
      id: 'kerastase_genesis_serum',
      category: 'Scalp Serum',
      name: 'Genesis Anti Hair-Fall Serum',
      brand: 'Kérastase',
      tip: 'Post-wash scalp support for growth-focused routines.',
      description: 'A silky leave-on scalp serum designed for fragile roots and shedding-prone hair. Its lightweight texture melts into the scalp without residue, making it perfect after cleansing and before your styling ritual. With consistent use, it helps create a healthier scalp environment where stronger strands can thrive.',
      auraTip: 'Apply section by section on a clean scalp, then massage for one full minute to stimulate circulation. Pair with a low-tension styling day once or twice weekly to protect new growth and preserve density.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/kerastase_genesis_serum.jpg',
    ),
    Product(
      id: 'kerastase_specifique_night',
      category: 'Scalp Serum',
      name: 'Spécifique Anti-Dandruff Night Serum',
      brand: 'Kérastase',
      tip: 'Post-wash scalp comfort support for dandruff-prone routines.',
      description: 'This overnight scalp treatment targets visible flakes while soothing irritation and dryness at the root. The finish is featherlight, so it feels elegant rather than heavy even on finer hair. It supports a calmer scalp barrier, which is key for long-term shine and comfort.',
      auraTip: 'Use on towel-dried or dry scalp on nights when tightness appears. Focus on itch-prone zones and avoid over-applying to lengths so your scalp receives the full benefit.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/kerastase_specifique_night.jpg',
    ),
    Product(
      id: 'yr_dandruff_serum',
      category: 'Scalp Serum',
      name: 'Anti-Dandruff Scalp Serum',
      brand: 'Yves Rocher',
      tip: 'Use on scalp zones that feel irritated or flaky.',
      description: 'A botanical scalp concentrate that helps rebalance oil and flake-prone roots with a refreshing, clean feel. It absorbs quickly and layers well in minimalist routines. Ideal when your scalp needs daily comfort without a heavy treatment step.',
      auraTip: 'Apply directly to part lines and tap in gently with fingertips instead of scratching the scalp. Use consistently between wash days to keep irritation cycles under control.',
      priceTier: '\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/yr_dandruff_serum.jpg',
    ),
    Product(
      id: 'yr_shampoo_oily',
      category: 'Shampoo',
      name: 'Purifying Shampoo Oily Scalp',
      brand: 'Yves Rocher',
      tip: 'A lightweight cleanse when scalp buildup appears.',
      description: 'A clarifying yet balanced shampoo that removes excess sebum and product buildup from the scalp. It leaves roots light and airy while preserving softness through the mid-lengths. Perfect for reset days when hair feels flat or overloaded.',
      auraTip: 'Massage the scalp for 45-60 seconds before rinsing to fully lift oil and debris. Follow with conditioner only on lengths to keep volume at the roots.',
      priceTier: '\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/yr_shampoo_oily.jpg',
    ),
    Product(
      id: 'yr_cond_oily',
      category: 'Conditioner',
      name: 'Balancing Conditioner Oily Scalp',
      brand: 'Yves Rocher',
      tip: 'Apply from mid-length to ends only.',
      description: 'A lightweight balancing conditioner that softens hair without collapsing movement. It hydrates dry ends while keeping the overall finish fresh and clean. Great for oily-scalp routines that still need polish and slip.',
      auraTip: 'Use a small amount and keep it below the jawline for best bounce. Rinse with cool water to seal shine and prolong freshness.',
      priceTier: '\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/yr_cond_oily.jpg',
    ),
    Product(
      id: 'yr_shampoo_repair',
      category: 'Shampoo',
      name: 'Repair Shampoo',
      brand: 'Yves Rocher',
      tip: 'Good for strands that feel weak or brittle.',
      description: 'A gentle reparative cleanser formulated to support weakened, overworked hair fibers. It cleanses without stripping, helping brittle strands feel smoother and more resilient over time. The result is hair that feels cleaner, softer, and more manageable for styling.',
      auraTip: 'Lather twice on heavy oil days: first cleanse removes buildup, second cleanse treats the hair fiber. Keep water lukewarm to avoid further dryness.',
      priceTier: '\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/yr_shampoo_repair.jpg',
    ),
    Product(
      id: 'yr_cond_repair',
      category: 'Conditioner',
      name: 'Repair Conditioner',
      brand: 'Yves Rocher',
      tip: 'Restore softness after cleansing.',
      description: 'This repairing conditioner smooths rough cuticles and improves combability immediately after rinsing. It adds flexibility to stressed lengths so hair feels less brittle and more touchable. A dependable everyday recovery step for dry or damaged hair.',
      auraTip: 'Detangle with fingers while conditioner is in to reduce breakage. Leave for 2-3 minutes, then rinse thoroughly for soft, airy ends.',
      priceTier: '\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/yr_cond_repair.jpg',
    ),
    Product(
      id: 'yr_shampoo_volume',
      category: 'Shampoo',
      name: 'Volume Shampoo',
      brand: 'Yves Rocher',
      tip: 'Ideal before volume-focused styling days.',
      description: 'A body-boosting cleanser that refreshes roots while keeping lengths light and buoyant. It creates an ideal base for blowouts and airy wave styling by reducing residue that causes collapse. Hair feels clean, lifted, and easy to shape.',
      auraTip: 'Concentrate shampoo at the scalp and let rinse-through clean the ends. Pair with mousse at roots for long-lasting lift.',
      priceTier: '\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/yr_shampoo_volume.jpg',
    ),
    Product(
      id: 'yr_cond_volume',
      category: 'Conditioner',
      name: 'Volume Conditioner',
      brand: 'Yves Rocher',
      tip: 'Keeps bounce without flattening the roots.',
      description: 'A featherweight conditioner designed to maintain movement while lightly hydrating lengths. It helps preserve softness and shine without sacrificing volume. Best for fine to medium hair that needs balance rather than richness.',
      auraTip: 'Use only a coin-sized amount and keep it on ends. Comb through gently and rinse well for a polished, airy finish.',
      priceTier: '\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/yr_cond_volume.jpg',
    ),
    Product(
      id: 'yr_mask_hydration',
      category: 'Mask',
      name: 'Hydration Hair Mask',
      brand: 'Yves Rocher',
      tip: 'Weekly hydration boost for dry lengths.',
      description: 'A moisture-rich mask that restores softness to thirsty lengths and rough ends. It wraps the hair fiber in hydration while keeping the finish silky rather than greasy. Ideal as a weekly ritual for maintaining shine and flexibility.',
      auraTip: 'Apply after shampoo and leave 5-10 minutes under a warm towel for deeper absorption. Rinse until hair feels plush but weightless.',
      priceTier: '\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/yr_mask_hydration.jpg',
    ),
    Product(
      id: 'yr_heat_protectant',
      category: 'Heat Protection',
      name: 'Botanical Heat Protectant',
      brand: 'Yves Rocher',
      tip: 'Use before any Dyson styling step.',
      description: 'A botanical thermal shield that cushions strands before airflow and heat styling. It helps reduce roughness and moisture loss while preserving natural softness. The mist leaves a clean finish that layers well with mousse or leave-ins.',
      auraTip: 'Mist section by section on damp hair, then comb through for even coverage. Let it sit for a minute before using your Dyson tool.',
      priceTier: '\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/yr_heat_protectant.jpg',
    ),
    Product(
      id: 'body_shop_tea_tree_scrub',
      category: 'Scalp Scrub',
      name: 'Tea Tree Purifying Scalp Scrub',
      brand: 'The Body Shop',
      tip: 'Use before shampoo to clear buildup.',
      description: 'A refreshing pre-shampoo scalp exfoliator that removes buildup, oil, and dulling residue from the roots. Tea tree freshness leaves the scalp feeling purified and breathable. It transforms wash day into a true reset ritual.',
      auraTip: 'Massage gently with fingertips for one minute before rinsing. Follow with shampoo only when needed, especially if the scalp still feels oily.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/body_shop_tea_tree_scrub.jpg',
    ),
    Product(
      id: 'body_shop_banana_mask',
      category: 'Mask',
      name: 'Banana Truly Nourishing Hair Mask',
      brand: 'The Body Shop',
      tip: 'Rich nourishing mask for dull lengths.',
      description: 'A creamy, indulgent mask that deeply nourishes dry or rough lengths with a plush, salon-like feel. It smooths the cuticle and leaves hair noticeably softer, glossier, and easier to style. Excellent for weekly hydration rituals.',
      auraTip: 'Use from mid-length to ends and leave for at least 7 minutes. Rinse with cool water to lock in shine and softness.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/body_shop_banana_mask.jpg',
    ),
    Product(
      id: 'gisou_shampoo',
      category: 'Shampoo',
      name: 'Honey Infused Hair Wash Shampoo',
      brand: 'Gisou',
      tip: 'Luxurious cleanse without over-drying.',
      description: 'A luxurious honey-infused cleanser that purifies while preserving softness and natural glow. It creates a rich, comforting lather that leaves hair fresh but never stripped. Perfect for premium wash days focused on shine and hydration balance.',
      auraTip: 'Emulsify in wet hands first, then apply at the scalp for an even cleanse. Let the foam rinse through the ends to prevent dryness.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/gisou_shampoo.jpg',
    ),
    Product(
      id: 'gisou_cond',
      category: 'Conditioner',
      name: 'Honey Infused Conditioner',
      brand: 'Gisou',
      tip: 'Smooths cuticle and adds shine.',
      description: 'A silky conditioner that replenishes moisture and gives lengths a polished, glossy finish. It improves slip instantly, reducing tangles and post-wash friction. Hair feels plush, reflective, and easier to detangle.',
      auraTip: 'Apply generously to lengths and let it sit 2-3 minutes before rinsing. Finger-comb while rinsing to smooth the cuticle with minimal breakage.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/gisou_cond.jpg',
    ),
    Product(
      id: 'gisou_mask',
      category: 'Mask',
      name: 'Honey Infused Hair Mask',
      brand: 'Gisou',
      tip: 'Intense moisture support for weekly ritual.',
      description: 'A rich treatment mask for deeper nourishment, elasticity, and luminous softness. It cocoons dry strands in moisture and helps restore suppleness after repeated heat styling. The finish is velvety and visibly healthier.',
      auraTip: 'Use once weekly and leave on for 10 minutes for spa-level softness. Pair with gentle towel drying to keep hydration sealed in.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/gisou_mask.jpg',
    ),
    Product(
      id: 'gisou_leave_in',
      category: 'Leave-in Conditioner',
      name: 'Honey Infused Leave-In Conditioner',
      brand: 'Gisou',
      tip: 'Use sparingly on damp lengths.',
      description: 'A lightweight leave-in veil that smooths frizz and adds touchable hydration through the day. It enhances softness and shine without weighing hair down when applied correctly. Ideal before air-dry or soft styling finishes.',
      auraTip: 'Mist lightly on damp mid-lengths and ends, then comb through. Skip this step when using richer leave-ins like Super Milk to avoid over-layering.',
      priceTier: '\$\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/gisou_leave_in.jpg',
    ),
    Product(
      id: 'limas_mask',
      category: 'Mask',
      name: 'Nourishing Hair Mask',
      brand: 'Limas',
      tip: 'Deep moisture reserve for dry ends.',
      description: 'A comforting hydration mask that softens rough texture and improves flexibility in dry lengths. It helps reduce brittleness while keeping strands smooth and glossy. Perfect for maintaining an elegant, healthy finish between salon visits.',
      auraTip: 'Apply after shampoo and clip hair up for 5-8 minutes. Rinse thoroughly to keep movement soft and natural.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/limas_mask.jpg',
    ),
    Product(
      id: 'limas_oil_serum',
      category: 'Hair Oil',
      name: 'Oil Serum',
      brand: 'Limas',
      tip: 'Finish with a drop for gloss and frizz control.',
      description: 'A polished finishing oil-serum that seals the cuticle and gives instant mirror-like shine. It tames flyaways and frizz while preserving softness and movement. The texture is elegant and buildable for different hair densities.',
      auraTip: 'Warm one to two drops between palms and press into ends only. Add a tiny extra drop on humid days for lasting frizz control.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/limas_oil_serum.jpg',
    ),
    Product(
      id: 'lush_super_milk',
      category: 'Leave-in Conditioner',
      name: 'Super Milk Conditioning Spray',
      brand: 'Lush',
      tip: 'Great air-dry base for hydration and softness.',
      description: 'A creamy, scented leave-in spray that gives instant softness, moisture, and manageability. It creates a plush base for natural air-dry routines while keeping strands touchably light. Excellent for preventing dryness through the day.',
      auraTip: 'Spray on damp hair in sections and scrunch gently for natural texture. Pair with a finishing oil on ends for a refined, glossy finish.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/lush_super_milk.jpg',
    ),
    Product(
      id: 'lush_roots_treatment',
      category: 'Pre-Shower Treatment',
      name: 'Roots Scalp Treatment',
      brand: 'Lush',
      tip: 'Apply before shower, then shampoo out.',
      description: 'A cooling pre-shower scalp mask that awakens tired roots and refreshes congested scalp zones. It helps remove heaviness and prepares the scalp for cleaner, more effective washing. The minty texture turns prep steps into a ritual moment.',
      auraTip: 'Apply directly on dry scalp before wash day and leave for 10-15 minutes. Massage gently, then rinse and shampoo thoroughly.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/lush_roots_treatment.jpg',
    ),
    Product(
      id: 'lush_hsuan_mask',
      category: 'Pre-Shower Treatment',
      name: "H'Suan Wen Hua Hair Treatment",
      brand: 'Lush',
      tip: 'Use as a pre-shower mask on treatment days.',
      description: 'A deeply nourishing pre-shower treatment that softens rough texture and restores suppleness to dry lengths. Its rich blend comforts dehydrated hair before cleansing. Hair feels smoother, fuller, and easier to style after rinsing.',
      auraTip: 'Use before shampoo on treatment days and keep it mostly on lengths. Leave 15-20 minutes, then rinse and cleanse for balanced softness.',
      priceTier: '\$\$',
      suitableFor: ['All'],
      imagePath: 'assets/images/lush_hsuan_mask.jpg',
    ),
    Product(
      id: 'lush_revive_moisturizer',
      category: 'Leave-in Conditioner',
      name: 'Revive Hair Moisturizer',
      brand: 'Lush',
      tip: 'Post-wash curl moisturizer for definition.',
      description: 'A rich leave-in cream designed for curls that need moisture, control, and shape memory. It enhances definition and keeps textured hair soft without crunch. Perfect for luxurious post-wash curl styling.',
      auraTip: 'Apply on very damp curls and scrunch upward to encourage definition. Layer with gel only when additional hold is needed.',
      priceTier: '\$\$',
      suitableFor: ['Curly'],
      imagePath: 'assets/images/lush_revive_moisturizer.jpg',
    ),
    Product(
      id: 'yumi_beauty_mousse',
      category: 'Mousse',
      name: 'Styling Mousse',
      brand: 'Yumi Beauty',
      tip: 'Adds airy hold and movement.',
      description: 'A cloud-light mousse that supports airy volume and soft texture without stiffness. It helps waves and curls hold shape while keeping movement elegant and touchable. Ideal for effortless, polished styling days.',
      auraTip: 'Apply to damp hair, rake through, then scrunch lightly for lift. Diffuse on low heat for extra body without frizz.',
      priceTier: '\$\$',
      suitableFor: ['Wavy', 'Curly'],
      imagePath: 'assets/images/yumi_beauty_mousse.jpg',
    ),
    Product(
      id: 'milkshake_mousse',
      category: 'Mousse',
      name: 'Lifestyling Volumizing Mousse',
      brand: 'Milk Shake',
      tip: 'Build volume without heavy residue.',
      description: 'A salon-style volumizing mousse that boosts body from root to mid-length while maintaining softness. It provides flexible hold and bounce for blowouts or wave styling. Hair feels fuller yet clean and lightweight.',
      auraTip: 'Distribute from roots to mid-lengths before styling. Blow-dry with directional lift at the roots for a refined, long-lasting volume finish.',
      priceTier: '\$\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/milkshake_mousse.jpg',
    ),
    Product(
      id: 'shea_moisture_gel',
      category: 'Gel',
      name: 'Curl Defining Styling Gel',
      brand: 'Shea Moisture',
      tip: 'Use on wavy/curly no-style dry days for hold.',
      description: 'A definition-focused gel that shapes waves and curls while controlling frizz through humidity. It creates a soft cast that protects pattern memory during drying. Once set, it leaves texture defined and polished.',
      auraTip: 'Apply over damp sections and scrunch to encourage clumps. Break the cast once fully dry with a tiny oil drop for a luxurious finish.',
      priceTier: '\$\$',
      suitableFor: ['Wavy', 'Curly'],
      imagePath: 'assets/images/shea_moisture_gel.jpg',
    ),
    Product(
      id: 'color_wow_hairspray',
      category: 'Hairspray',
      name: 'Style on Steroids Hairspray',
      brand: 'Color Wow',
      tip: 'Optional finishing hold for styled Airwrap looks.',
      description: 'A modern finishing spray that locks in shape while preserving touchable texture and shine. It adds hold without the crunchy, lacquered feel of traditional sprays. Excellent for maintaining polished Dyson styling through the day.',
      auraTip: 'Mist from 20-25 cm away after styling and let it settle for a few seconds. Focus on crown and face-framing pieces for elegant hold where it matters most.',
      priceTier: '\$\$\$',
      suitableFor: ['Straight', 'Wavy'],
      imagePath: 'assets/images/color_wow_hairspray.jpg',
    ),

  ];
}