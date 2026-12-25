enum AppRole { member, trainer, admin;

  static AppRole fromDb(String value) {
    switch (value.toLowerCase()) {
      case 'trainer': return AppRole.trainer;
      case 'admin': return AppRole.admin;
      case 'member':
      default: return AppRole.member;
    }
  }
  String get db => name;
  String get label => switch(this){AppRole.member=>'Member',AppRole.trainer=>'Trainer',AppRole.admin=>'Admin'};
}
