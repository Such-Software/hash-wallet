import 'package:hash_wallet/entities/new_ui_entities/list_item/list_item_regular_row.dart';
import 'package:hash_wallet/generated/i18n.dart';
import 'package:hash_wallet/new-ui/widgets/modal_page_wrapper.dart';
import 'package:hash_wallet/new-ui/widgets/receive_page/receive_top_bar.dart';
import 'package:hash_wallet/src/widgets/hash_image_widget.dart';
import 'package:hash_wallet/src/widgets/new_list_row/new_list_section.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key, required this.appVersion});

  final String appVersion;

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage> {
  @override
  Widget build(BuildContext context) {
    return ModalPageWrapper(
      topBar: ModalTopBar(
        title: S.of(context).about,
        leadingIcon: Icon(Icons.arrow_back_ios_new),
        leadingSemanticLabel: S.of(context).seed_alert_back,
        onLeadingPressed: Navigator.of(context).pop,
      ),
      content: Container(
          color: Theme.of(context).colorScheme.surface,
          child: Column(children: [
            Column(
              children: [
                Column(
                  spacing: 16,
                  children: [
                    SizedBox(),
                    HashImageWidget(
                      imageUrl: "assets/new-ui/hash_squircle_icon.svg",
                      width: 128,
                      height: 128,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          "Hash Bags",
                          style: TextStyle(fontSize: 32, fontWeight: FontWeight.w500),
                        ),
                        Text(widget.appVersion,
                            style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w500,
                                color: Theme.of(context).colorScheme.onSurfaceVariant))
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Wrap(
                        children: [
                          Text(
                            S.of(context).payment_made_easy,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 32),
                NewListSections(sections: {
                  "": [
                    ListItemRegularRow(
                        keyValue: "gh",
                        label: "GitHub",
                        onTap: () =>
                            launchUrl(Uri.https("github.com", "Such-Software/hash-wallet")),
                        trailingIconPath: "assets/new-ui/link_arrow.svg",
                        foregroundColor: Theme.of(context).colorScheme.primary,
                        trailingIconSize: 10),
                  ],
                })
              ],
            )
          ])),
    );
  }
}
