class HeroStory {
  final String id;
  final String title;
  final String heroName;
  final String profession;
  final String location;
  final String story;
  final String impact;
  final String imageUrl;
  final DateTime date;
  final int likes;
  final bool isFeatured;

  HeroStory({
    required this.id,
    required this.title,
    required this.heroName,
    required this.profession,
    required this.location,
    required this.story,
    required this.impact,
    this.imageUrl = "",
    required this.date,
    this.likes = 0,
    this.isFeatured = false,
  });
}

// Sample stories data
final List<HeroStory> sampleStories = [
  HeroStory(
    id: "1",
    title: "The Midnight Guardian",
    heroName: "Ramesh Kumar",
    profession: "Security Guard",
    location: "Mumbai, India",
    story: "For 15 years, Ramesh has been the night security guard at a residential complex. One night, he noticed smoke coming from a third-floor apartment. Without hesitation, he ran up, banged on doors, and helped evacuate 12 families before the fire spread. He suffered minor burns but saved everyone.",
    impact: "Saved 12 families (47 people) from a building fire. The local community raised funds for his medical treatment and children's education.",
    date: DateTime.now().subtract(const Duration(days: 30)),
    likes: 1247,
    isFeatured: true,
  ),
  HeroStory(
    id: "2",
    title: "Teaching Under the Bridge",
    heroName: "Priya Sharma",
    profession: "Teacher",
    location: "Delhi, India",
    story: "Priya noticed that children of migrant workers living under a bridge had no access to education. Every evening after her school job, she would come to the bridge with a small blackboard and teach them for free. She's been doing this for 8 years now.",
    impact: "Educated over 200 children. 15 of her students have now completed high school, and 3 are in college.",
    date: DateTime.now().subtract(const Duration(days: 45)),
    likes: 2156,
    isFeatured: true,
  ),
  HeroStory(
    id: "3",
    title: "The Garbage Angel",
    heroName: "Mary Johnson",
    profession: "Sanitation Worker",
    location: "New York, USA",
    story: "Mary has been a sanitation worker for 20 years. During her routes, she started noticing discarded items that were still usable. She began collecting them, cleaning them up, and donating them to homeless shelters. She's donated over 10,000 items.",
    impact: "Donated 10,000+ items to shelters. Started a 'Second Chance' program now adopted by the city.",
    date: DateTime.now().subtract(const Duration(days: 60)),
    likes: 892,
    isFeatured: false,
  ),
  HeroStory(
    id: "4",
    title: "Nurse During the Pandemic",
    heroName: "Sarah Chen",
    profession: "Nurse",
    location: "Seattle, USA",
    story: "During COVID-19, Sarah worked 16-hour shifts for months. She would video call families of dying patients so they could say goodbye. She held the hands of those who had no one. She contracted COVID twice but returned to work both times after recovery.",
    impact: "Cared for 500+ COVID patients. Facilitated over 100 family video calls during final moments.",
    date: DateTime.now().subtract(const Duration(days: 90)),
    likes: 3421,
    isFeatured: true,
  ),
  HeroStory(
    id: "5",
    title: "The Farmer Who Feeds Thousands",
    heroName: "Gurpreet Singh",
    profession: "Farmer",
    location: "Punjab, India",
    story: "Despite facing his own financial difficulties, Gurpreet donates 10% of his harvest every year to a local food bank. During the lockdown, he drove his tractor 50 km to deliver free vegetables to stranded migrant workers.",
    impact: "Fed over 5,000 people during lockdown. Inspired 20 other farmers to join his initiative.",
    date: DateTime.now().subtract(const Duration(days: 120)),
    likes: 1876,
    isFeatured: false,
  ),
  HeroStory(
    id: "6",
    title: "Delivering Hope",
    heroName: "Ahmed Hassan",
    profession: "Delivery Worker",
    location: "Cairo, Egypt",
    story: "Ahmed noticed that many elderly customers couldn't afford delivery fees. He started a personal initiative - every 10th delivery he makes, he uses his own money to deliver groceries free to an elderly person in need. He's done this for 3 years.",
    impact: "Made over 500 free deliveries to elderly citizens. Other delivery workers have now joined his cause.",
    date: DateTime.now().subtract(const Duration(days: 75)),
    likes: 756,
    isFeatured: false,
  ),
  HeroStory(
    id: "7",
    title: "The Firefighter's Promise",
    heroName: "Michael O'Brien",
    profession: "Firefighter",
    location: "Boston, USA",
    story: "After rescuing a 5-year-old boy from a house fire, Michael learned the boy lost all his toys. He organized the fire department to collect toys for children affected by fires. The program has now spread to 15 states.",
    impact: "Started 'Toys from Ashes' program. Donated toys to 10,000+ children across 15 states.",
    date: DateTime.now().subtract(const Duration(days: 150)),
    likes: 2543,
    isFeatured: true,
  ),
  HeroStory(
    id: "8",
    title: "Cleaning with Compassion",
    heroName: "Rosa Martinez",
    profession: "Hospital Janitor",
    location: "Los Angeles, USA",
    story: "Rosa works as a janitor in a children's hospital. She noticed lonely children and started bringing small toys and drawing pictures for them during her breaks. The children call her 'Mama Rosa'. She's been doing this for 12 years.",
    impact: "Brought smiles to thousands of sick children. Hospital officially recognized her with a 'Heart of Gold' award.",
    date: DateTime.now().subtract(const Duration(days: 200)),
    likes: 1654,
    isFeatured: false,
  ),
];