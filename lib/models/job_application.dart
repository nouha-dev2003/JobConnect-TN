
import 'job.dart';

class JobApplication {
  final Job job;
  String status;

  JobApplication({
    required this.job,
    this.status = 'En attente',
  });
}
