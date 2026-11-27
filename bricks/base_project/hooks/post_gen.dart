import 'dart:io';
import 'package:mason/mason.dart';

void run(HookContext context) {
  final useRiverpod = context.vars['use_riverpod'] as bool? ?? false;
  final useBloc = context.vars['use_bloc'] as bool? ?? false;
  final useCubit = context.vars['use_cubit'] as bool? ?? false;

  final presentationPath = 'lib/features/sample/presentation';
  
  if (!useRiverpod) {
    _deleteDirectory('$presentationPath/providers');
  }
  if (!useBloc) {
    _deleteDirectory('$presentationPath/bloc');
  }
  if (!useCubit) {
    _deleteDirectory('$presentationPath/cubit');
  }
}

void _deleteDirectory(String path) {
  final directory = Directory(path);
  if (directory.existsSync()) {
    directory.deleteSync(recursive: true);
  }
}
