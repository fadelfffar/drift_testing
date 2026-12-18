// Plain data types consumed by the UI layer.
//
// They intentionally carry no Drift annotations or generated code so widgets
// never depend on the persistence package.

/// The person behind the résumé and their availability.
class Profile {
  const Profile({
    required this.id,
    required this.fullName,
    required this.headline,
    required this.summary,
    required this.email,
    required this.phone,
    required this.location,
    required this.website,
    required this.github,
    required this.linkedin,
    required this.openToWork,
  });

  final int id;
  final String fullName;
  final String headline;
  final String summary;
  final String email;
  final String phone;
  final String location;
  final String? website;
  final String? github;
  final String? linkedin;
  final bool openToWork;
}

/// A role held at a company, together with its bullet highlights.
class Experience {
  const Experience({
    required this.id,
    required this.role,
    required this.company,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.isCurrent,
    required this.description,
    required this.highlights,
  });

  final int id;
  final String role;
  final String company;
  final String? location;
  final DateTime startDate;
  final DateTime? endDate;
  final bool isCurrent;
  final String description;
  final List<String> highlights;
}

/// A single skill with its category and proficiency level (0–5).
class Skill {
  const Skill({
    required this.id,
    required this.name,
    required this.category,
    required this.level,
  });

  final int id;
  final String name;
  final String category;
  final int level;
}

/// A degree or course of study.
class Education {
  const Education({
    required this.id,
    required this.school,
    required this.degree,
    required this.fieldOfStudy,
    required this.location,
    required this.startDate,
    required this.endDate,
    required this.description,
  });

  final int id;
  final String school;
  final String degree;
  final String? fieldOfStudy;
  final String? location;
  final DateTime startDate;
  final DateTime? endDate;
  final String? description;
}

/// A portfolio project with its parsed tech stack.
class Project {
  const Project({
    required this.id,
    required this.name,
    required this.description,
    required this.techStack,
    required this.url,
  });

  final int id;
  final String name;
  final String description;
  final List<String> techStack;
  final String? url;
}
