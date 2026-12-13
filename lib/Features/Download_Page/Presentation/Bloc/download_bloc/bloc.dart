import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ritim/Features/Download_Page/Domain/useCases/download_file.dart';
import 'package:ritim/Features/Download_Page/Presentation/Bloc/download_bloc/state.dart';

import 'event.dart';

class DownloadBloc extends Bloc<DownloadEvent, DownloadState> {
  final DownloadFile downloadFile;

  DownloadBloc(this.downloadFile) : super(DownloadState.initial()) {
    on<DownloadFileEvent>(_mapDownloadFileEventToState);
  }

  Future<void> _mapDownloadFileEventToState(
    DownloadFileEvent event,
    Emitter<DownloadState> emit,
  ) async {
    try {
      emit(state.copyWith(status: DownloadStatus.loading));

      await downloadFile(
        songFile: event.songFilePath,
        songName: event.songName,
        platform: event.platform,
      );

      emit(state.copyWith(status: DownloadStatus.success));
    } catch (error) {
      emit(state.copyWith(status: DownloadStatus.error));
    }
  }
}
