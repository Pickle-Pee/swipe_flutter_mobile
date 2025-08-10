import 'package:flutter/material.dart';
import '../pdf_viewer/pdf_viewer_page.dart';

class UserAgreementPage extends StatelessWidget {
  const UserAgreementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const PDFViewerPage(
      pdfAssetPath: 'assets/pdf/user_agreement.pdf',
      title: 'Пользовательское соглашение',
    );
  }
}
