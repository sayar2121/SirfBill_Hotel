part of 'windows_auto_updater.dart';

mixin _UpdateDialogDownloadMixin on State<_UpdateDialog> {
  set _isDownloading(bool value);
  double get _progress;
  set _progress(double value);
  set _statusText(String value);

  Future<void> _startDownloadAndInstall() async {
    if (widget.info.downloadUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Download URL is empty!')),
      );
      return;
    }

    // On Windows desktop, download the installer and launch it
    if (!kIsWeb && Platform.isWindows) {
      setState(() {
        _isDownloading = true;
        _progress = 0.0;
        _statusText = 'Downloading update installer...';
      });

      try {
        final tempDir = await getTemporaryDirectory();
        final isZip = widget.info.downloadUrl.toLowerCase().endsWith('.zip');
        final fileExtension = isZip ? 'zip' : 'exe';
        final filePath = '${tempDir.path}\\app-update.$fileExtension';

        // Delete any existing partial download
        final existingFile = File(filePath);
        if (await existingFile.exists()) {
          try {
            await existingFile.delete();
          } catch (_) {}
        }

        debugPrint(
            '[AutoUpdater] Downloading from ${widget.info.downloadUrl} to $filePath');

        bool downloadSucceeded = false;

        try {
          await _getUpdaterDio().download(
            widget.info.downloadUrl,
            filePath,
            options: Options(
              followRedirects: true,
              maxRedirects: 8,
            ),
            onReceiveProgress: (received, total) {
              if (total > 0) {
                if (mounted) {
                  setState(() {
                    _progress = received / total;
                    _statusText =
                        'Downloading: ${(_progress * 100).toStringAsFixed(0)}%';
                  });
                }
              } else {
                if (mounted) {
                  setState(() {
                    _statusText =
                        'Downloading (${(received / (1024 * 1024)).toStringAsFixed(1)} MB)...';
                  });
                }
              }
            },
          );

          final checkFile = File(filePath);
          if (await checkFile.exists() && await checkFile.length() > 1000) {
            downloadSucceeded = true;
          }
        } catch (dioError) {
          debugPrint(
              '[AutoUpdater] Dio download error: $dioError. Attempting fallback via curl.exe...');
        }

        // Fallback: Use system curl.exe (with -k to bypass invalid SSL certificates on Windows)
        if (!downloadSucceeded) {
          if (mounted) {
            setState(() {
              _statusText = 'Downloading via system curl...';
            });
          }
          final curlProcess = await Process.run('curl.exe', [
            '-k', // Insecure / ignore missing local CA certificates
            '-L', // Follow redirects (GitHub -> AWS S3)
            '-f', // Fail on HTTP errors
            '--retry', '3',
            '-o', filePath,
            widget.info.downloadUrl,
          ]);

          final checkFile = File(filePath);
          if (curlProcess.exitCode == 0 &&
              await checkFile.exists() &&
              await checkFile.length() > 1000) {
            downloadSucceeded = true;
            debugPrint(
                '[AutoUpdater] Download succeeded via curl.exe (${await checkFile.length()} bytes)');
          } else {
            throw Exception(
                'Download failed via network and curl fallback: ${curlProcess.stderr}');
          }
        }

        if (mounted) {
          setState(() {
            _statusText = 'Launching installer...';
          });
        }

        final downloadedFile = File(filePath);
        if (!await downloadedFile.exists() ||
            await downloadedFile.length() < 1000) {
          throw Exception(
              'Downloaded file is invalid or incomplete (${await downloadedFile.length()} bytes)');
        }

        final app = File(Platform.resolvedExecutable);

        if (isZip) {
          final sep = Platform.pathSeparator;
          final updaterFile = File('${app.parent.path}${sep}updater.exe');
          final updaterExists = await updaterFile.exists();
          debugPrint(
              '[AutoUpdater] updater.exe path: ${updaterFile.path}, exists: $updaterExists');

          if (updaterExists) {
            debugPrint(
                '[AutoUpdater] Launching updater.exe with package: $filePath');
            await Process.start(
              updaterFile.path,
              [
                '--wait-pid',
                '$pid',
                '--install-dir',
                app.parent.path,
                '--package',
                filePath,
                '--restart-exe',
                app.path,
              ],
              mode: ProcessStartMode.detached,
            );
            await Future.delayed(const Duration(milliseconds: 500));
            exit(0);
          } else {
            // updater.exe is missing — cannot silently update. Open releases page.
            debugPrint(
                '[AutoUpdater] updater.exe NOT found at ${updaterFile.path}. Opening releases page.');
            if (mounted) {
              setState(() {
                _isDownloading = false;
                _statusText = 'Opening browser for manual download...';
              });
            }
            final releaseUri = Uri.parse(
                'https://github.com/naiyo-24/SirfBill_Restraunt/releases/latest');
            if (await canLaunchUrl(releaseUri)) {
              await launchUrl(releaseUri, mode: LaunchMode.externalApplication);
            }
            return;
          }
        }

        // For .exe installers: create a batch script launcher
        final sep = Platform.pathSeparator;
        final launcherBat = File('${tempDir.path}${sep}launch_setup.bat');
        final batContent = '''
@echo off
timeout /t 2 /nobreak >nul
start "" "$filePath" /VERYSILENT /CLOSEAPPLICATIONS /RESTARTAPPLICATIONS /NORESTART
exit
''';
        await launcherBat.writeAsString(batContent);
        debugPrint(
            '[AutoUpdater] Created launcher script: ${launcherBat.path}');

        await Process.start(
          'cmd.exe',
          ['/c', launcherBat.path],
          mode: ProcessStartMode.detached,
        );

        await Future.delayed(const Duration(milliseconds: 500));
        exit(0);
      } catch (e) {
        debugPrint('[AutoUpdater] Download or execution failed: $e');
        if (mounted) {
          setState(() {
            _isDownloading = false;
            _statusText = 'Update failed: $e';
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Update failed: $e'),
              backgroundColor: Colors.redAccent,
              duration: const Duration(seconds: 8),
              action: SnackBarAction(
                label: 'Download Manually',
                textColor: Colors.white,
                onPressed: () async {
                  final uri = Uri.parse(
                      'https://github.com/naiyo-24/SirfBill_Restraunt/releases/latest');
                  if (await canLaunchUrl(uri)) {
                    await launchUrl(uri, mode: LaunchMode.externalApplication);
                  }
                },
              ),
            ),
          );
        }
      }
    } else {
      // Fallback: open download URL in browser
      final uri = Uri.parse(widget.info.downloadUrl);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      }
    }
  }
}
