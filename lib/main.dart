import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'data/repositories/card_repository.dart';
import 'data/repositories/pair_repository.dart';
import 'data/repositories/subject_repository.dart';
import 'data/services/local_storage_service.dart';
import 'viewmodels/game_viewmodel.dart';
import 'viewmodels/subject_viewmodel.dart';
import 'ui/app_shell.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = LocalStorageService();
  await storage.init();

  final subjectRepo = SubjectRepository(storage);
  final pairRepo = PairRepository(storage);

  await subjectRepo.load();
  await pairRepo.load();

  runApp(MemoryApp(
    storage: storage,
    subjectRepo: subjectRepo,
    pairRepo: pairRepo,
  ));
}

class MemoryApp extends StatelessWidget {
  final LocalStorageService storage;
  final SubjectRepository subjectRepo;
  final PairRepository pairRepo;

  const MemoryApp({
    super.key,
    required this.storage,
    required this.subjectRepo,
    required this.pairRepo,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => GameViewModel(CardRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => SubjectViewModel(subjectRepo, pairRepo),
        ),
      ],
      child: MaterialApp(
        title: 'Jogo da Memória',
        debugShowCheckedModeBanner: false,
        theme: ThemeData.dark(),
        home: const AppShell(),
      ),
    );
  }
}
