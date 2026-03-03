// ================== MODEL ==================
class TreatmentItem {
  final String title;
  final String detail;
  final String icon;

  const TreatmentItem({
    required this.title,
    required this.detail,
    required this.icon,
  });
}

class DiseaseContent {
  final String label;
  final String title;
  final String scientificName;
  final String description;
  final double severity01;
  final List<TreatmentItem> treatments;
  final List<String> prevention;

  const DiseaseContent({
    required this.label,
    required this.title,
    required this.scientificName,
    required this.description,
    required this.severity01,
    required this.treatments,
    required this.prevention,
  });
}

// ================== DATABASE ==================
final Map<String, DiseaseContent> diseaseDB = {

  // ===================================================================
  // POTATO
  // ===================================================================

  "potato___early_blight": DiseaseContent(
    label: "potato___early_blight",
    title: "Potato Early Blight",
    scientificName: "Alternaria solani",
    description:
    "Early blight is a common fungal disease that starts on older leaves. "
        "You will see brown-to-black spots with clear concentric rings (target pattern). "
        "Leaves may turn yellow, dry up, and fall early. If severe, it reduces tuber size and yield, "
        "especially during warm weather with frequent rain or irrigation splash.",
    severity01: 0.65,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Leaves",
        detail:
        "Cut and destroy heavily infected lower leaves to reduce spore spread. Do not compost infected parts.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Protective Fungicide",
        detail:
        "Spray a protective fungicide (e.g., mancozeb/chlorothalonil) at early symptoms and repeat as label suggests.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Systemic Option (If Severe)",
        detail:
        "If disease is spreading fast, use a recommended systemic fungicide (rotate chemistry to prevent resistance).",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Reduce Leaf Wetness",
        detail:
        "Stop overhead irrigation if possible. Water near soil and irrigate in the morning so leaves dry quickly.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Improve Plant Strength",
        detail:
        "Maintain balanced nutrition—avoid excess nitrogen and ensure enough potassium to help plant tolerance.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use certified seed tubers and tolerant varieties if available.",
      "Rotate fields for 2–3 years (avoid potato/tomato in the same field repeatedly).",
      "Keep proper spacing and remove weeds for airflow.",
      "Mulch to reduce soil splash onto leaves.",
      "Remove volunteer potato plants after harvest and clean residues.",
      "Avoid overcrowding and keep the canopy dry.",
    ],
  ),

  "potato___healthy": DiseaseContent(
    label: "potato___healthy",
    title: "Healthy Potato",
    scientificName: "—",
    description:
    "No visible disease symptoms are detected. Leaves look normal green, "
        "without spots, molds, yellow halos, or drying patterns. Growth appears healthy.",
    severity01: 0.05,
    treatments: const [
      TreatmentItem(
        title: "No Treatment Needed",
        detail:
        "The plant looks healthy. Continue normal care and regular monitoring.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Routine Monitoring",
        detail:
        "Check leaves (especially lower leaves) every few days for early spots or sudden yellowing.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Maintain balanced fertilization and proper irrigation.",
      "Avoid waterlogging; ensure drainage in the field.",
      "Remove weeds that can hold pests and disease.",
      "Use clean tools and avoid damaging plants during field work.",
      "Scout regularly in wet/cool weather when blights spread faster.",
    ],
  ),

  "potato___late_blight": DiseaseContent(
    label: "potato___late_blight",
    title: "Potato Late Blight",
    scientificName: "Phytophthora infestans",
    description:
    "Late blight is a highly destructive disease that spreads very quickly in cool, wet and humid conditions. "
        "Symptoms include water-soaked patches that turn dark brown/black, often starting at leaf edges. "
        "In humid weather, white cotton-like growth may appear on the underside of lesions. "
        "It can also infect stems and tubers, causing rotting and total crop failure if untreated.",
    severity01: 0.92,
    treatments: const [
      TreatmentItem(
        title: "Immediate Removal",
        detail:
        "Remove and destroy infected leaves/plants quickly to reduce spread to healthy plants.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Emergency Fungicide Program",
        detail:
        "Apply late blight fungicides immediately. Use a recommended product and follow label intervals strictly.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Rotate Fungicides",
        detail:
        "Avoid using the same fungicide repeatedly. Rotate modes of action to reduce resistance risk.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Reduce Humidity",
        detail:
        "Avoid overhead irrigation, increase spacing/ventilation, and keep leaves dry as much as possible.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Protect Tubers",
        detail:
        "If disease pressure is high, harvest carefully and store only healthy tubers. Remove rotten tubers immediately.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use disease-free seed tubers from trusted sources.",
      "Start preventive sprays during cool/wet periods (especially after rain).",
      "Ensure good drainage and avoid standing water.",
      "Remove volunteer potatoes and plant residues after harvest.",
      "Do not plant near infected fields; maintain field hygiene.",
      "Use tolerant varieties if available in your region.",
    ],
  ),

  // ===================================================================
  // RICE
  // ===================================================================

  "rice___bacterial_leaf_blight": DiseaseContent(
    label: "rice___bacterial_leaf_blight",
    title: "Rice Bacterial Leaf Blight",
    scientificName: "Xanthomonas oryzae pv. oryzae",
    description:
    "Bacterial leaf blight causes yellowing and drying of leaves, often starting from the tip and moving downward. "
        "Lesions look long, wavy, and water-soaked, later turning straw-colored. "
        "It becomes severe after storms, strong wind, heavy rain, or when plants are wounded. "
        "High nitrogen and dense planting increase risk.",
    severity01: 0.75,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Debris",
        detail:
        "Collect and destroy heavily infected leaves and crop residues. Keep bunds and field edges clean.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Balance Fertilizer",
        detail:
        "Reduce excess nitrogen. Apply balanced fertilizer and ensure potassium to improve plant strength.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Water Management",
        detail:
        "Avoid deep continuous flooding during severe infection. Maintain recommended water level for your variety.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Bactericide (Local Advice)",
        detail:
        "In some areas, copper-based sprays or recommended bactericides may help if used early. Follow local extension advice.",
        icon: "drop",
      ),
    ],
    prevention: const [
      "Use resistant/tolerant rice varieties if available.",
      "Use healthy, clean seed and avoid infected seedlings.",
      "Avoid very dense planting; ensure airflow.",
      "Do not apply too much nitrogen at once—split doses.",
      "Control weeds and keep field sanitation.",
      "Avoid plant injury during weeding and field operations.",
    ],
  ),

  "rice___brown_spot": DiseaseContent(
    label: "rice___brown_spot",
    title: "Rice Brown Spot",
    scientificName: "Bipolaris oryzae",
    description:
    "Brown spot is a fungal disease that forms small brown lesions with grey centers on leaves. "
        "Spots may increase and merge, causing leaf drying. It is often worse when plants are weak due to poor soil fertility, "
        "drought stress, or nutrient deficiency (commonly potassium). Severe infection can reduce grain filling and yield.",
    severity01: 0.60,
    treatments: const [
      TreatmentItem(
        title: "Correct Nutrient Deficiency",
        detail:
        "Apply balanced fertilizer, especially potassium. Improve soil health with proper amendments if needed.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Fungicide If Severe",
        detail:
        "If leaf damage is spreading fast, use a recommended fungicide according to local guidance and label directions.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Remove Residues",
        detail:
        "After harvest, remove or properly manage infected straw and stubble to reduce next season infection.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Improve Field Conditions",
        detail:
        "Avoid drought stress. Maintain proper water level and avoid sudden dry-wet cycles.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use healthy seed and consider seed treatment before sowing.",
      "Maintain balanced fertilization (especially potassium).",
      "Proper irrigation and avoid drought stress.",
      "Field sanitation: manage infected residues after harvest.",
      "Avoid very dense planting; ensure airflow in crop canopy.",
    ],
  ),

  "rice___healthy": DiseaseContent(
    label: "rice___healthy",
    title: "Healthy Rice",
    scientificName: "—",
    description:
    "No disease symptoms detected. Leaves appear uniformly green without lesions, streaks, mold growth, or drying patterns. "
        "Crop growth looks normal.",
    severity01: 0.05,
    treatments: const [
      TreatmentItem(
        title: "No Treatment Needed",
        detail: "The crop looks healthy. Continue regular care and monitoring.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Routine Scouting",
        detail:
        "Check leaves weekly (or more often in rainy season) for early spots or streaks.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use clean seed and good nursery management.",
      "Maintain balanced nutrients and proper irrigation.",
      "Keep field weed-free and maintain bund hygiene.",
      "Avoid excess nitrogen and split fertilizer doses.",
    ],
  ),

  "rice___leaf_blast": DiseaseContent(
    label: "rice___leaf_blast",
    title: "Rice Leaf Blast",
    scientificName: "Magnaporthe oryzae",
    description:
    "Leaf blast is a serious fungal disease. It produces diamond-shaped or spindle lesions with a grey/white center "
        "and brown margins. In cool, humid weather it spreads quickly and can later attack neck/panicle, causing major yield loss. "
        "High nitrogen and dense planting increase severity.",
    severity01: 0.85,
    treatments: const [
      TreatmentItem(
        title: "Early Fungicide Spray",
        detail:
        "Apply recommended blast fungicide at early symptom stage. Repeat as label suggests, especially under high humidity.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Reduce Excess Nitrogen",
        detail:
        "Avoid heavy nitrogen top-dressing during infection. Split N doses and keep nutrition balanced.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Improve Airflow",
        detail:
        "Avoid dense canopy. Ensure recommended plant spacing and remove weeds to improve airflow.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Remove Hotspots",
        detail:
        "If a small area is heavily infected, manage that area carefully to reduce spread (avoid moving through it when wet).",
        icon: "cut",
      ),
    ],
    prevention: const [
      "Use blast-resistant varieties whenever possible.",
      "Avoid too much nitrogen; apply in split doses.",
      "Maintain proper spacing and avoid shaded overcrowded areas.",
      "Keep fields clean; manage weeds and residues.",
      "Monitor especially during cool, cloudy, humid weather.",
    ],
  ),

  "rice___leaf_scald": DiseaseContent(
    label: "rice___leaf_scald",
    title: "Rice Leaf Scald",
    scientificName: "Microdochium oryzae",
    description:
    "Leaf scald causes large oval or irregular lesions that often start at leaf tips and edges. "
        "Lesions may look greyish-green at first, then turn brown with a wavy margin, giving a 'scalded' appearance. "
        "It is more common in humid conditions and in fields with dense canopy.",
    severity01: 0.65,
    treatments: const [
      TreatmentItem(
        title: "Remove Severe Leaves",
        detail:
        "If feasible, remove heavily infected leaf parts in small plots to reduce spread.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Fungicide If Spreading",
        detail:
        "Use a recommended fungicide if disease is progressing quickly. Follow local advice and label directions.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Improve Field Aeration",
        detail:
        "Reduce dense planting and control weeds so leaves dry faster after rain or irrigation.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Balanced Nutrition",
        detail:
        "Maintain balanced fertilizer and avoid plant stress—weak plants are more affected.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use tolerant varieties if available.",
      "Avoid dense planting; maintain recommended spacing.",
      "Balanced fertilization; avoid overuse of nitrogen.",
      "Manage residues and keep field sanitation.",
      "Monitor in humid weather and treat early if needed.",
    ],
  ),

  "rice___narrow_brown_spot": DiseaseContent(
    label: "rice___narrow_brown_spot",
    title: "Rice Narrow Brown Spot",
    scientificName: "Cercospora janseana",
    description:
    "This disease causes narrow, linear brown lesions that follow leaf veins. "
        "Lesions may join together, reducing green leaf area and lowering photosynthesis. "
        "It is more severe in nutrient-poor fields and under humid conditions.",
    severity01: 0.65,
    treatments: const [
      TreatmentItem(
        title: "Fungicide (If Severe)",
        detail:
        "If lesions are increasing fast, apply a recommended fungicide per local guidelines and label directions.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Improve Soil Fertility",
        detail:
        "Correct nutrient imbalance—ensure potassium and overall balanced fertilizer to strengthen plants.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Field Sanitation",
        detail:
        "Manage infected residues after harvest to reduce carryover infection.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Water & Stress Control",
        detail:
        "Avoid drought stress and maintain stable water management for healthier plants.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use healthy seed and consider seed treatment.",
      "Balanced fertilization (especially potassium).",
      "Good drainage and proper water management.",
      "Avoid dense planting; allow airflow and sunlight.",
      "Remove residues and weeds that maintain humidity.",
    ],
  ),

  // ===================================================================
  // TOMATO
  // ===================================================================

  "tomato___bacterial_spot": DiseaseContent(
    label: "tomato___bacterial_spot",
    title: "Tomato Bacterial Spot",
    scientificName: "Xanthomonas spp.",
    description:
    "Bacterial spot causes small dark brown/black spots on leaves, often with a yellow halo. "
        "Spots can merge, leading to leaf drop. On fruit, it can cause raised, rough, scabby lesions. "
        "It spreads through splashing water, contaminated tools, and infected seedlings, especially in warm wet weather.",
    severity01: 0.75,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Parts",
        detail:
        "Remove and destroy infected leaves/fruits. Do not compost. Clean up fallen infected leaves.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Copper-based Spray",
        detail:
        "Use copper-based bactericide/fungicide sprays as per label and local guidance (best when applied early).",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Avoid Spreading",
        detail:
        "Do not touch/walk through plants when wet. Disinfect pruning tools and hands.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Improve Airflow",
        detail:
        "Stake plants and prune lower leaves carefully to reduce humidity and leaf wetness.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use disease-free seedlings and treated seeds.",
      "Avoid overhead watering; use drip/soil-level irrigation.",
      "Rotate crops 2–3 years (avoid tomato/pepper in same spot).",
      "Sanitize tools and trays; remove crop debris.",
      "Maintain spacing and stake plants for airflow.",
    ],
  ),

  "tomato___early_blight": DiseaseContent(
    label: "tomato___early_blight",
    title: "Tomato Early Blight",
    scientificName: "Alternaria solani",
    description:
    "Early blight is a fungal disease that usually starts on older/lower leaves. "
        "It causes brown spots with concentric rings (target pattern), yellowing, and early leaf drop. "
        "It spreads by rain splash and survives in crop debris and soil. Severe infection reduces fruit yield and quality.",
    severity01: 0.65,
    treatments: const [
      TreatmentItem(
        title: "Remove Lower Infected Leaves",
        detail:
        "Prune infected lower leaves to stop spread upward. Destroy infected parts (don’t compost).",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Protective Fungicide",
        detail:
        "Apply protective fungicide (mancozeb/chlorothalonil) and repeat as per label, especially after rain.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Mulch to Stop Splash",
        detail:
        "Apply mulch (straw/plastic) around the base to prevent soil splash carrying spores to leaves.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Boost Plant Health",
        detail:
        "Avoid plant stress—ensure proper watering, balanced nutrition, and avoid excessive nitrogen.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Rotate crops and remove old plant debris after harvest.",
      "Water at soil level; avoid wetting leaves.",
      "Stake/prune for airflow; avoid overcrowding.",
      "Use healthy seedlings and clean tools.",
      "Apply preventive fungicide during rainy periods if needed.",
    ],
  ),

  "tomato___healthy": DiseaseContent(
    label: "tomato___healthy",
    title: "Healthy Tomato",
    scientificName: "—",
    description:
    "No visible symptoms detected. Leaves look healthy green with no spots, mold growth, curling, mosaic pattern, or webbing. "
        "Plant growth appears normal.",
    severity01: 0.05,
    treatments: const [
      TreatmentItem(
        title: "No Treatment Needed",
        detail: "Continue normal care and regular monitoring.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Weekly Scouting",
        detail:
        "Check lower leaves first and observe for early spots, insects, or curling.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Maintain balanced fertilizer and avoid overusing nitrogen.",
      "Water consistently but avoid waterlogging.",
      "Keep weeds controlled and remove dead leaves.",
      "Stake plants for airflow and easy monitoring.",
    ],
  ),

  "tomato___late_blight": DiseaseContent(
    label: "tomato___late_blight",
    title: "Tomato Late Blight",
    scientificName: "Phytophthora infestans",
    description:
    "Late blight is extremely destructive and can destroy a tomato crop quickly in cool, wet conditions. "
        "Lesions are dark, water-soaked, and expand rapidly. White mold may appear on the underside of leaves in humidity. "
        "It can infect stems and fruit, causing firm brown rot. Immediate action is needed.",
    severity01: 0.95,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Plants",
        detail:
        "Remove infected plants/leaves immediately to prevent spread. Seal and dispose safely; don’t compost.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Emergency Fungicide Spray",
        detail:
        "Apply recommended late blight fungicide immediately. Repeat as label suggests—timing is critical.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Rotate Fungicide Types",
        detail:
        "Alternate fungicide mode-of-action to reduce resistance. Follow local agricultural advice.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Reduce Leaf Wetness",
        detail:
        "Avoid overhead watering; water early morning at soil level. Improve airflow by spacing and pruning.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Harvest & Sorting",
        detail:
        "Harvest healthy fruits early if disease pressure is high. Store only healthy fruits and remove any rotting ones.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use resistant varieties if available and plant healthy seedlings.",
      "Start preventive sprays during wet/cool season if late blight is common in your area.",
      "Avoid overhead irrigation and keep foliage dry.",
      "Ensure spacing and airflow; prune lower leaves.",
      "Remove volunteer tomatoes/potatoes and old crop debris.",
    ],
  ),

  "tomato___leaf_mold": DiseaseContent(
    label: "tomato___leaf_mold",
    title: "Tomato Leaf Mold",
    scientificName: "Passalora fulva",
    description:
    "Leaf mold is a fungal disease common in greenhouse or humid conditions. "
        "Yellow patches appear on the upper leaf surface, while olive-green to brown velvety mold grows underneath. "
        "Severe cases cause leaf drop and reduced yield, mostly due to high humidity and poor ventilation.",
    severity01: 0.70,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Leaves",
        detail:
        "Remove affected leaves to reduce spore load. Dispose safely—do not compost.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Reduce Humidity",
        detail:
        "Increase ventilation, open windows/doors (greenhouse), reduce canopy density, and keep leaves dry.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Fungicide Spray",
        detail:
        "Apply a recommended fungicide if infection spreads. Repeat based on label and humidity conditions.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Avoid Wet Leaves",
        detail:
        "Water at soil level; avoid late evening watering that keeps leaves wet overnight.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Keep humidity low (especially at night) and ensure airflow.",
      "Use resistant varieties and healthy seedlings.",
      "Avoid overhead irrigation; use drip/soil watering.",
      "Remove plant debris and sanitize greenhouse tools.",
      "Maintain proper plant spacing and pruning.",
    ],
  ),

  "tomato___mosaic_virus": DiseaseContent(
    label: "tomato___mosaic_virus",
    title: "Tomato Mosaic Virus",
    scientificName: "Tobamovirus group (e.g., TMV/ToMV)",
    description:
    "Mosaic virus causes light and dark green mottling (mosaic pattern), leaf curling or distortion, and stunted growth. "
        "Fruit may be smaller and unevenly ripened. This is a viral disease—there is no direct cure. "
        "It spreads through infected seedlings, contaminated hands/tools, and sometimes insects.",
    severity01: 0.85,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Plants",
        detail:
        "Uproot and destroy infected plants early to stop spread to healthy plants.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Disinfect Tools & Hands",
        detail:
        "Wash hands and disinfect tools after handling infected plants to avoid mechanical spread.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Control Vectors",
        detail:
        "Manage aphids/whiteflies and remove weeds that can carry viruses (control methods as recommended locally).",
        icon: "search",
      ),
      TreatmentItem(
        title: "Avoid Plant Stress",
        detail:
        "Keep plants healthy with balanced nutrition and consistent watering—stressed plants show stronger symptoms.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use virus-free seeds/seedlings from trusted sources.",
      "Sanitize nursery trays, tools, and hands regularly.",
      "Control insect vectors early and remove weeds.",
      "Avoid smoking/tobacco contact near plants (can carry related viruses).",
      "Remove infected plants quickly when first seen.",
    ],
  ),

  "tomato___powdery_mildew": DiseaseContent(
    label: "tomato___powdery_mildew",
    title: "Tomato Powdery Mildew",
    scientificName: "Erysiphales (powdery mildew fungi)",
    description:
    "Powdery mildew appears as white powder-like patches on leaves and sometimes stems. "
        "Leaves may yellow, curl, and dry, reducing photosynthesis and yield. "
        "It often develops when days are warm and nights are cool, and in crowded plants with poor airflow.",
    severity01: 0.70,
    treatments: const [
      TreatmentItem(
        title: "Remove Badly Infected Leaves",
        detail:
        "Remove leaves with heavy white growth to lower spore load and improve airflow.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Fungicide/Sulfur Spray",
        detail:
        "Apply sulfur or other recommended fungicide early. Repeat as label suggests.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Improve Airflow",
        detail:
        "Prune excess leaves, stake plants, and reduce crowding so leaves dry faster.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Avoid Excess Nitrogen",
        detail:
        "Too much nitrogen makes soft leaf growth that powdery mildew infects easily—keep fertilizer balanced.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Provide spacing and airflow; avoid dense canopy.",
      "Water at the base; avoid wetting foliage late day.",
      "Use resistant varieties where available.",
      "Monitor early and treat at first sign.",
      "Keep field clean and remove old infected leaves.",
    ],
  ),

  "tomato___septoria_leaf_spot": DiseaseContent(
    label: "tomato___septoria_leaf_spot",
    title: "Tomato Septoria Leaf Spot",
    scientificName: "Septoria lycopersici",
    description:
    "Septoria leaf spot causes many small round spots with grey centers and dark borders, often starting on lower leaves. "
        "Leaves turn yellow and drop, moving upward if not controlled. "
        "It spreads through water splash and survives on crop debris; common in rainy/humid weather.",
    severity01: 0.78,
    treatments: const [
      TreatmentItem(
        title: "Remove Lower Leaves",
        detail:
        "Remove infected lower leaves to slow upward spread. Dispose safely; don’t compost.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Fungicide Program",
        detail:
        "Apply protective fungicide regularly during wet weather and after rain, following label directions.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Mulch & Reduce Splash",
        detail:
        "Use mulch around base to stop soil splash carrying spores to leaves.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Stake & Airflow",
        detail:
        "Stake plants and prune moderately for airflow; leaves dry faster and disease spreads less.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Rotate crops and remove infected debris after season.",
      "Avoid overhead watering; irrigate at soil level.",
      "Use mulch and keep plants off the ground.",
      "Space plants and stake for airflow.",
      "Do not work in plants when wet; sanitize tools.",
    ],
  ),

  "tomato___spider_mites_two_spotted_spider_mite": DiseaseContent(
    label: "tomato___spider_mites_two_spotted_spider_mite",
    title: "Tomato Spider Mites",
    scientificName: "Tetranychus urticae",
    description:
    "Spider mites are tiny pests (not a fungus). They suck sap from leaves, causing yellow stippling, bronzing, and drying. "
        "Fine webbing may appear on the underside of leaves and between stems. "
        "Infestation increases in hot, dry weather and dusty conditions. Severe attack can weaken the whole plant.",
    severity01: 0.70,
    treatments: const [
      TreatmentItem(
        title: "Water Jet Under Leaves",
        detail:
        "Spray strong water under leaves to physically remove mites and webs (repeat every few days).",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Use Soap/Neem/Miticide",
        detail:
        "Apply insecticidal soap/neem oil or a recommended miticide. Cover underside of leaves well.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Remove Heavily Infested Leaves",
        detail:
        "Cut and destroy heavily infested leaves to reduce population quickly.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Reduce Heat & Dust Stress",
        detail:
        "Keep soil moist (not waterlogged) and reduce dust—mites spread faster in dry dusty areas.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Protect Beneficial Insects",
        detail:
        "Avoid unnecessary strong insecticides that kill natural predators (lady beetles, predatory mites).",
        icon: "search",
      ),
    ],
    prevention: const [
      "Keep plants well-watered; mites explode in dry stress.",
      "Check underside of leaves weekly, especially in hot weather.",
      "Keep area dust-free and remove weeds around plants.",
      "Encourage beneficial insects; use selective sprays when needed.",
      "Isolate new seedlings and inspect before mixing with old plants.",
    ],
  ),

  "tomato___target_spot": DiseaseContent(
    label: "tomato___target_spot",
    title: "Tomato Target Spot",
    scientificName: "Corynespora cassiicola",
    description:
    "Target spot is a fungal disease that forms brown circular lesions with concentric rings on leaves. "
        "It can also infect stems and fruit, causing dark spots and reducing market quality. "
        "It becomes severe in warm, humid weather, especially in dense foliage with long leaf-wetness periods.",
    severity01: 0.72,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Leaves",
        detail:
        "Remove infected leaves to reduce spores and improve airflow. Dispose safely.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Apply Fungicide",
        detail:
        "Use a recommended fungicide program during humid/rainy weather. Rotate fungicide groups to prevent resistance.",
        icon: "drop",
      ),
      TreatmentItem(
        title: "Reduce Leaf Wetness",
        detail:
        "Avoid overhead watering; water in morning at soil level. Improve spacing and pruning.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Clean Field Sanitation",
        detail:
        "Remove crop residues and infected fallen leaves from the field to reduce reinfection.",
        icon: "cut",
      ),
    ],
    prevention: const [
      "Crop rotation and removal of old debris after harvest.",
      "Proper spacing and staking to reduce humidity.",
      "Avoid overhead irrigation and keep leaves dry.",
      "Use healthy seedlings and sanitize tools.",
      "Monitor early in warm/humid season and treat promptly.",
    ],
  ),

  "tomato___yellow_leaf_curl_virus": DiseaseContent(
    label: "tomato___yellow_leaf_curl_virus",
    title: "Yellow Leaf Curl Virus",
    scientificName: "Begomovirus (TYLCV group)",
    description:
    "This viral disease causes leaves to curl upward, become thick, small, and yellow. Plants become stunted and produce fewer flowers and fruits. "
        "It spreads mainly through whiteflies. Viral diseases have no direct cure—early removal and vector control is the best approach.",
    severity01: 0.95,
    treatments: const [
      TreatmentItem(
        title: "Remove Infected Plants Early",
        detail:
        "Uproot and destroy infected plants early to stop virus spread through whiteflies.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Control Whiteflies",
        detail:
        "Use yellow sticky traps + approved insecticides if needed. Focus on young leaves where whiteflies gather.",
        icon: "search",
      ),
      TreatmentItem(
        title: "Weed & Alternate Host Control",
        detail:
        "Remove weeds around the field that support whiteflies and virus infection.",
        icon: "cut",
      ),
      TreatmentItem(
        title: "Protect Nearby Healthy Plants",
        detail:
        "If outbreak is starting, protect the remaining plants with strict whitefly control and good sanitation.",
        icon: "search",
      ),
    ],
    prevention: const [
      "Use resistant/tolerant tomato varieties if available.",
      "Use insect-proof netting in nursery/seedling stage.",
      "Install yellow sticky traps early and monitor whitefly count.",
      "Keep field clean: remove weeds and old crop residues.",
      "Avoid planting next to infected tomato fields.",
    ],
  ),
};