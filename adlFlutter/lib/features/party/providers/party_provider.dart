import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repository/party_repository.dart';

final partyRepositoryProvider = Provider<PartyRepository>((ref) {
  return PartyRepository();
});

