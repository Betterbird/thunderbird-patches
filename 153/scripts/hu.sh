# Script will only work if Windows system locale is set to UTF-8 !!

# Fix strings in appstrings.properties.
sed -i -e 's/Thunderbird/Betterbird/' chrome/hu/locale/hu/messenger/appstrings.properties

# Fix a bad translation: configured-cert-failure-use-anyway-v2 uses { $errorMsg }, but only $errorCode is available.
sed -i -e 's/a következő hibával sikertelen: { $errorMsg }\.$/sikertelen, hibakód: { $errorCode }./' localization/hu/messenger/smime/smime.ftl

# Original string:
# <!ENTITY folderContextStartupFolder.label "Startup Folder">
echo "<!ENTITY folderContextStartupFolder.label \"Indítási mappa\">" >> chrome/hu/locale/hu/messenger/messenger.dtd

# Original strings:
# quick-filter-bar-untagged-button =
#     .tooltiptext = Show messages with no tags
# quick-filter-bar-tagged-button =
#     .tooltiptext = Show messages with one or more tags. Right-click to clear individual tag selection.
echo "quick-filter-bar-untagged-button ="                      >> localization/hu/messenger/about3Pane.ftl
echo "    .tooltiptext = Címke nélküli üzenetek megjelenítése" >> localization/hu/messenger/about3Pane.ftl
echo "quick-filter-bar-tagged-button ="                        >> localization/hu/messenger/about3Pane.ftl
echo "    .tooltiptext = Egy vagy több címkével ellátott üzenetek megjelenítése. Kattintson a jobb egérgombbal az egyes címkék kijelölésének törléséhez." >> localization/hu/messenger/about3Pane.ftl

# Original strings:
# enable-gloda-search-encrypted-label =
#     .label = Enable search in encrypted messages (stores decrypted copy locally)
echo "enable-gloda-search-encrypted-label ="                                                                  >> localization/hu/messenger/preferences/preferences.ftl
echo "    .label = Keresés engedélyezése titkosított üzenetekben (a visszafejtett másolatot helyben tárolja)" >> localization/hu/messenger/preferences/preferences.ftl

# Original strings:
# menuitem-recent-files =
#     .label = Recent File(s)…
# context-menuitem-recent-files =
#     .label = Attach Recent File(s)…
echo "menuitem-recent-files ="                  >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "    .label = Legutóbbi fájlok…"           >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "context-menuitem-recent-files ="          >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "    .label = Legutóbbi fájlok csatolása…" >> localization/hu/messenger/messengercompose/messengercompose.ftl

# Original strings:
# menu-multi-line-all-folders =
#     .label = Multi-line View On All Folders
echo "menu-multi-line-all-folders ="                >> localization/hu/messenger/menubar.ftl
echo "    .label = Többsoros nézet minden mappában" >> localization/hu/messenger/menubar.ftl

# Original strings:
# compose-send-plain-or-html-option =
#     .label = Plain Text or HTML
#     .accesskey = O
# compose-send-plain-or-html-description = If no styling is used in the message, send Plain Text. Otherwise, send HTML only.
echo "compose-send-plain-or-html-option ="    >> localization/hu/messenger/preferences/preferences.ftl
echo "    .label = Egyszerű szöveg vagy HTML" >> localization/hu/messenger/preferences/preferences.ftl
echo "compose-send-plain-or-html-description = Ha nem használ stílust az üzenetben, küldjön egyszerű szöveget. Ellenkező esetben csak HTML-t küldjön." >> localization/hu/messenger/preferences/preferences.ftl

echo "compose-send-plain-or-html-menu-item =" >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "    .label = Egyszerű szöveg vagy HTML" >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "    .accesskey = v"                     >> localization/hu/messenger/messengercompose/messengercompose.ftl

# Movemail
# Strings from https://hg.mozilla.org/l10n-central/hu/file/4f7f9535fbf5005b3b5c87003a0e7ce761013e5a/mail/chrome/messenger/localMsgs.properties
echo "movemailCantOpenSpoolFile=A(z) %S levélgyűjtőfájl megnyitása sikertelen."                       >> chrome/hu/locale/hu/messenger/localMsgs.properties
echo "movemailCantCreateLock=Nem sikerült létrehozni a(z) %S zárolófájlt. A movemail működéséhez zárolófájlokat kell létrehozni a levélgyűjtő könyvtárban. Sok rendszeren az a legjobb módszer, ha a gyűjtőkönyvtár hozzáférési jogosultsága 01777." >> chrome/hu/locale/hu/messenger/localMsgs.properties
echo "movemailCantDeleteLock=A(z) %S zárolófájl törlése sikertelen."                                  >> chrome/hu/locale/hu/messenger/localMsgs.properties
echo "movemailCantTruncateSpoolFile=A(z) %S levélgyűjtőfájl csonkolása sikertelen."                   >> chrome/hu/locale/hu/messenger/localMsgs.properties
echo "movemailSpoolFileNotFound=A levélgyűjtőfájl nem található."                                     >> chrome/hu/locale/hu/messenger/localMsgs.properties
echo "movemailCantParseSpool=%S gyűjtőfájl nem dolgozható fel. A fájl sérült vagy érvénytelen lehet." >> chrome/hu/locale/hu/messenger/localMsgs.properties
echo "serverType-movemail=Unix Movemail"                                                              >> chrome/hu/locale/hu/messenger/messenger.properties

echo "account-action-add-movemail-account ="  >> localization/hu/messenger/accountManager.ftl
echo "    .label = Movemail-fiók hozzáadása…" >> localization/hu/messenger/accountManager.ftl
echo "    .accesskey = v"                     >> localization/hu/messenger/accountManager.ftl
echo "file-new-movemail-account ="            >> localization/hu/messenger/menubar.ftl
echo "    .label = Movemail-fiók…"            >> localization/hu/messenger/menubar.ftl
echo "    .accesskey = M"                     >> localization/hu/messenger/menubar.ftl

# Unread/seleted status
echo "unreadMsgStatus=Olvasatlan: %S"  >> chrome/hu/locale/hu/messenger/messenger.properties
echo "selectedMsgStatus=Kijelölve: %S" >> chrome/hu/locale/hu/messenger/messenger.properties
echo "totalMsgStatus=Összesen: %S"     >> chrome/hu/locale/hu/messenger/messenger.properties

# Original strings:
# vertical-tabs-label =
#     .label = Enable vertical tabs
#     .accesskey = v
# attachments-display-top-label =
#     .label = Display attachment list above message
#     .accesskey = p
echo "vertical-tabs-label ="                                      >> localization/hu/messenger/preferences/preferences.ftl
echo "    .label = Lapsáv függőleges megjelenítése"               >> localization/hu/messenger/preferences/preferences.ftl
echo "    .accesskey = v"                                         >> localization/hu/messenger/preferences/preferences.ftl
echo "attachments-display-top-label ="                            >> localization/hu/messenger/preferences/preferences.ftl
echo "    .label = Mellékletlista megjelenítése az üzenet fölött" >> localization/hu/messenger/preferences/preferences.ftl
echo "    .accesskey = f"                                         >> localization/hu/messenger/preferences/preferences.ftl

# Original strings:
# restore-tabs-session-label =
#     .value = Restore tabs on startup:
# restore-all-tabs =
#     .label = All tabs
#     .accesskey = t
# restore-system-tabs =
#     .label = System tabs
#     .accesskey = s
# restore-no-tabs =
#     .label = None
#     .accesskey = n
echo "restore-tabs-session-label ="                  >> localization/hu/messenger/preferences/preferences.ftl
echo "    .value = Lapok visszaállítása indításkor:" >> localization/hu/messenger/preferences/preferences.ftl
echo "restore-all-tabs ="                            >> localization/hu/messenger/preferences/preferences.ftl
echo "    .label = Összes lap"                       >> localization/hu/messenger/preferences/preferences.ftl
echo "    .accesskey = s"                            >> localization/hu/messenger/preferences/preferences.ftl
echo "restore-system-tabs ="                         >> localization/hu/messenger/preferences/preferences.ftl
echo "    .label = Rendszerlapok"                    >> localization/hu/messenger/preferences/preferences.ftl
echo "    .accesskey = R"                            >> localization/hu/messenger/preferences/preferences.ftl
echo "restore-no-tabs ="                             >> localization/hu/messenger/preferences/preferences.ftl
echo "    .label = Egyik sem"                        >> localization/hu/messenger/preferences/preferences.ftl
echo "    .accesskey = E"                            >> localization/hu/messenger/preferences/preferences.ftl

# Original strings:
# menu-view-layout-widethread =
#     .label = Wide Thread View
#     .accesskey = T
# menu-view-layout-stacked =
#     .label = Stacked View
#     .accesskey = S
echo "menu-view-layout-widethread ="         >> localization/hu/messenger/menubar.ftl
echo "    .label = Széles üzenetlista nézet" >> localization/hu/messenger/menubar.ftl
echo "    .accesskey = l"                    >> localization/hu/messenger/menubar.ftl
echo "menu-view-layout-stacked ="            >> localization/hu/messenger/menubar.ftl
echo "    .label = Egymás alatti nézet"      >> localization/hu/messenger/menubar.ftl
echo "    .accesskey = E"                    >> localization/hu/messenger/menubar.ftl

# Original strings:
# other-action-msg-edit-headers =
#     .label = Edit Headers…
#     .accesskey = H
# msg-edit-dialog-title = Edit Headers
# msg-edit-cancel-button = Cancel
# msg-edit-restore-button = Restore
#     .title = Show the original value
# msg-edit-update-button = Update
echo "other-action-msg-edit-headers ="               >> localization/hu/messenger/messenger.ftl
echo "    .label = Fejlécek szerkesztése…"           >> localization/hu/messenger/messenger.ftl
echo "    .accesskey = F"                            >> localization/hu/messenger/messenger.ftl
echo "msg-edit-dialog-title = Fejlécek szerkesztése" >> localization/hu/messenger/messenger.ftl
echo "msg-edit-cancel-button = Mégse"                >> localization/hu/messenger/messenger.ftl
echo "msg-edit-restore-button = Visszaállítás"       >> localization/hu/messenger/messenger.ftl
echo "    .title = Az eredeti érték megjelenítése"   >> localization/hu/messenger/messenger.ftl
echo "msg-edit-update-button = Frissítés"            >> localization/hu/messenger/messenger.ftl

# Original strings:
# quick-filter-bar-negate =
#     .title = Right-click or Ctrl+Enter on a button negates the result.
#       For the text and tag filter, any negated button creates an AND condition.
#       When the tag filter is negated, selecting a tag button adds respective messages to the list of untagged messages.
#       Examples:
#       • [Starred] and [Tags] negated: Show all messages which are Not ‘Starred’ AND Not ‘Tagged’.
#       • [Subject] negated and [Body] selected: Show all messages where ‘Subject’ Does Not Contain “word” AND ‘Body’ Contains “word”.
#       • [Any of] with [Important] negated and [Work] and [Personal] selected:
#       Show all tagged messages which Do Not have the ‘Important’ tag AND which have the ‘Work’ OR the ‘Personal’ tag.
echo "quick-filter-bar-negate ="                                                                                   >> localization/hu/messenger/about3Pane.ftl
echo "    .title = Egy gombon a jobb kattintás vagy a Ctrl+Enter megfordítja (tagadja) a feltételt."               >> localization/hu/messenger/about3Pane.ftl
echo "      A szöveg- és címkeszűrőnél minden tagadott gomb ÉS feltételt hoz létre."                               >> localization/hu/messenger/about3Pane.ftl
echo "      Ha a címkeszűrő tagadva van, egy címkegomb kiválasztása hozzáadja a megfelelő üzeneteket a címkézetlen üzenetek listájához." >> localization/hu/messenger/about3Pane.ftl
echo "      Példák:"                                                                                               >> localization/hu/messenger/about3Pane.ftl
echo "      • [Csillagozott] és [Címkék] tagadva: minden üzenet, amely NEM csillagozott ÉS NEM címkézett."         >> localization/hu/messenger/about3Pane.ftl
echo "      • [Tárgy] tagadva és [Levéltörzs] kiválasztva: minden üzenet, amelynél a „Tárgy” NEM tartalmazza a „szó” kifejezést ÉS a „Levéltörzs” tartalmazza a „szó” kifejezést." >> localization/hu/messenger/about3Pane.ftl
echo "      • [Bármely] mód, [Fontos] tagadva, [Munka] és [Személyes] kiválasztva:"                                >> localization/hu/messenger/about3Pane.ftl
echo "      minden címkézett üzenet, amelyen NINCS „Fontos” címke, ÉS amelyen van „Munka” VAGY „Személyes” címke." >> localization/hu/messenger/about3Pane.ftl

# New in 128:

# Threading on menu:
# mail-context-unthread-message =
#     .label = Unthread Message
#     .accesskey = U
# mail-context-reset-message-threading =
#     .label = Restore Original Threading
#     .accesskey = R
echo "mail-context-unthread-message ="                 >> localization/hu/messenger/messenger.ftl
echo "    .label = Üzenet kivétele a témacsoportból"   >> localization/hu/messenger/messenger.ftl
echo "    .accesskey = v"                              >> localization/hu/messenger/messenger.ftl
echo "mail-context-reset-message-threading ="          >> localization/hu/messenger/messenger.ftl
echo "    .label = Eredeti témacsoport helyreállítása" >> localization/hu/messenger/messenger.ftl
echo "    .accesskey = E"                              >> localization/hu/messenger/messenger.ftl

# Disable account:
# account-disabled =
#   .label = Account disabled
echo "account-disabled ="       >> localization/hu/messenger/accountSettings.ftl
echo "  .label = Fiók letiltva" >> localization/hu/messenger/accountSettings.ftl

# Search AB via display name and nickname.
# quick-filter-bar-match-addressbook =
#     .label = Match Address Book
#     .tooltiptext = Match on Display Name (begins with) or Nickname (exact) from your address books
echo "quick-filter-bar-match-addressbook ="    >> localization/hu/messenger/about3Pane.ftl
echo "    .label = Egyeztetés a címjegyzékkel" >> localization/hu/messenger/about3Pane.ftl
echo "    .tooltiptext = Egyeztetés a címjegyzékekben szereplő megjelenő névvel (kezdete) vagy becenévvel (pontos egyezés)" >> localization/hu/messenger/about3Pane.ftl

# Fix "qr-export-pane-header = Export accounts to { -brand-product-name } Mobile"
sed -i -e 's/^qr-export-pane-header\(.*\){ -brand-product-name }\(.*\)/qr-export-pane-header\1Thunderbird\2/' localization/hu/messenger/preferences/preferences.ftl
sed -i -e 's/^qr-export-get-app\(.*\){ -brand-product-name }\(.*\)/qr-export-get-app\1Thunderbird\2/' localization/hu/messenger/preferences/preferences.ftl
sed -i -e 's/^qr-export-no-accounts\(.*\){ -brand-product-name }\(.*\)/qr-export-no-accounts\1Thunderbird\2/' localization/hu/messenger/preferences/preferences.ftl
sed -i -e 's/^qr-export-scan-step1\(.*\){ -brand-product-name }\(.*\)/qr-export-scan-step1\1Thunderbird\2/' localization/hu/messenger/preferences/preferences.ftl
sed -i -e 's/QR-kódot a { -brand-product-name }del/QR-kódot a Thunderbirddel/' localization/hu/messenger/preferences/preferences.ftl

# New in 140:

# Original strings:
# menu-view-layout-horizontal =
#    .label = Horizontal View
#    .accesskey = z
echo "menu-view-layout-horizontal =" >> localization/hu/messenger/menubar.ftl
echo "    .label = Vízszintes nézet" >> localization/hu/messenger/menubar.ftl
echo "    .accesskey = V"            >> localization/hu/messenger/menubar.ftl

# Original strings:
# <!ENTITY storeOnUpdated.label     "Store updated articles">
# <!ENTITY storeOnUpdated.accesskey "u">
# <!ENTITY storeOnUpdatedInfo.label "For Atom or JSON feeds with the &lt;updated&gt; tag. If the publisher changes the value, store the article instead of treating it as a duplicate.">
# <!ENTITY storeWebPageArchive.label "Store an archive of the web page with the article">
# <!ENTITY storeWebPageArchive.accesskey "w">
echo "<!ENTITY storeOnUpdated.label \"Frissített cikkek tárolása\">"                            >> chrome/hu/locale/hu/messenger-newsblog/feed-subscriptions.dtd
echo "<!ENTITY storeOnUpdated.accesskey \"s\">"                                                 >> chrome/hu/locale/hu/messenger-newsblog/feed-subscriptions.dtd
echo "<!ENTITY storeOnUpdatedInfo.label \"Az &lt;updated&gt; címkét tartalmazó Atom- vagy JSON-hírforrásokhoz. Ha a közzétevő módosítja az értéket, a cikk tárolásra kerül, és nem számít ismétlődésnek.\">" >> chrome/hu/locale/hu/messenger-newsblog/feed-subscriptions.dtd
echo "<!ENTITY storeWebPageArchive.label \"A weboldal archívumának tárolása a cikkel együtt\">" >> chrome/hu/locale/hu/messenger-newsblog/feed-subscriptions.dtd
echo "<!ENTITY storeWebPageArchive.accesskey \"w\">"                                            >> chrome/hu/locale/hu/messenger-newsblog/feed-subscriptions.dtd

# Original strings:
# run-filters-on-incoming-msgs =
#   .label = Run filters on incoming messages
echo "run-filters-on-incoming-msgs ="                  >> localization/hu/messenger/folderprops.ftl
echo "  .label = Szűrők futtatása a bejövő üzeneteken" >> localization/hu/messenger/folderprops.ftl

# Original strings:
# carddav-directory-sync-warning =
#    CardDAV: Some data was dropped by the server, please check the Error Console for details
#carddav-directory-sync-failed =
#    CardDAV: Synchronisation with the server failed, please check the Error Console for details
echo "carddav-directory-sync-warning ="                                                                 >> localization/hu/messenger/addressbook/abCardDAVProperties.ftl
echo "    CardDAV: A kiszolgáló eldobott néhány adatot, a részletekért nézze meg a hibakonzolt"         >> localization/hu/messenger/addressbook/abCardDAVProperties.ftl
echo "carddav-directory-sync-failed ="                                                                  >> localization/hu/messenger/addressbook/abCardDAVProperties.ftl
echo "    CardDAV: A szinkronizálás a kiszolgálóval sikertelen, a részletekért nézze meg a hibakonzolt" >> localization/hu/messenger/addressbook/abCardDAVProperties.ftl

# New Gloda facets:
# gloda.message.attr._subjectMatches.facetNameLabel=Subject
# gloda.message.attr._bodyMatches.facetNameLabel=Body
echo "gloda.message.attr._subjectMatches.facetNameLabel=Tárgy"   >> chrome/hu/locale/hu/messenger/gloda.properties
echo "gloda.message.attr._bodyMatches.facetNameLabel=Levéltörzs" >> chrome/hu/locale/hu/messenger/gloda.properties

# Categories:
echo "about-addressbook-details-categories-header = Kategóriák"      >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "about-addressbook-column-header-categories2 = Kategóriák"      >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "  .title = Rendezés kategóriák szerint"                        >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "about-addressbook-column-header-a11y-categories2 ="            >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "  .aria-label = Kategóriák"                                    >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "about-addressbook-column-label-categories2 ="                  >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "  .label = Kategóriák"                                         >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "about-addressbook-cell-categories2 ="                          >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "  .aria-label = Kategóriák"                                    >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "  .title = { \$title }"                                        >> localization/hu/messenger/addressbook/aboutAddressBook.ftl
echo "vcard-categories-header = Kategóriák"                          >> localization/hu/messenger/addressbook/vcard.ftl
echo "vcard-category-add = Kategória hozzáadása"                     >> localization/hu/messenger/addressbook/vcard.ftl
echo "vcard-category-input-label = Kategória"                        >> localization/hu/messenger/addressbook/vcard.ftl
echo "vcard-category-input-title = Kategória neve"                   >> localization/hu/messenger/addressbook/vcard.ftl

# Migrated to Fluent in 153:

# Original strings:
# search-add-group-button =
#   .label = +( )
#   .tooltiptext = Add a new group
echo "search-add-group-button ="              >> localization/hu/messenger/searchWidgets.ftl
echo "  .label = +( )"                        >> localization/hu/messenger/searchWidgets.ftl
echo "  .tooltiptext = Új csoport hozzáadása" >> localization/hu/messenger/searchWidgets.ftl

echo "search-attrib-expires = Lejárat"       >> localization/hu/messenger/searchWidgets.ftl
echo "search-attrib-categories = Kategóriák" >> localization/hu/messenger/searchWidgets.ftl

# Strings for searching all mail accounts:
# search-all-mail-accounts =
#   .label = Search all mail accounts
#   .accesskey = m
echo "search-all-mail-accounts ="                   >> localization/hu/messenger/searchDialog.ftl
echo "  .label = Keresés az összes levelezőfiókban" >> localization/hu/messenger/searchDialog.ftl
echo "  .accesskey = f"                             >> localization/hu/messenger/searchDialog.ftl

# New in 153:

echo "recent-sort-order-combined ="                                                        >> localization/hu/messenger/preferences/preferences.ftl
echo "  .label = { recent-sort-order-mru.label } + { recent-sort-order-alphabetic.label }" >> localization/hu/messenger/preferences/preferences.ftl

# Close to tray:
# close-to-tray-label =
#   .label = When { -brand-short-name } is closed, move it to the tray
#   .accesskey = c
# start-in-tray-label =
#   .label = Start { -brand-short-name } in the tray
#   .accesskey = S
# echo "minimize-to-tray-label ="                                                      >> localization/hu/messenger/preferences/preferences.ftl
# echo "  .label = Ha a { -brand-short-name } minimalizálva van, áthelyezés a tálcára" >> localization/hu/messenger/preferences/preferences.ftl
# echo "  .accesskey = m"                                                              >> localization/hu/messenger/preferences/preferences.ftl
echo "close-to-tray-label ="                                                           >> localization/hu/messenger/preferences/preferences.ftl
echo "  .label = Ha a { -brand-short-name } be van zárva, áthelyezés a tálcára"        >> localization/hu/messenger/preferences/preferences.ftl
echo "  .accesskey = b"                                                                >> localization/hu/messenger/preferences/preferences.ftl
echo "start-in-tray-label ="                                                           >> localization/hu/messenger/preferences/preferences.ftl
echo "  .label = A { -brand-short-name } indítása a tálcán"                            >> localization/hu/messenger/preferences/preferences.ftl
echo "  .accesskey = i"                                                                >> localization/hu/messenger/preferences/preferences.ftl

echo "system-tray-menuitem-quit = Kilépés a { -brand-full-name }ből" >> localization/hu/messenger/menubar.ftl

# Web Page Archive per message:
# copy-attach-web-page-archive =
#   .label = Attach Web Page Archive
#   .tooltiptext = Create a copy of the selected feed message with attached Web Page Archive
echo "copy-attach-web-page-archive ="                                                                    >> localization/hu/messenger/feeds.ftl
echo "  .label = Weboldal archívumának csatolása"                                                        >> localization/hu/messenger/feeds.ftl
echo "  .tooltiptext = Másolat készítése a kijelölt hírforrás-üzenetről a weboldal csatolt archívumával" >> localization/hu/messenger/feeds.ftl

# Collapse All Folders
# folder-collapse-all-folders =
#     .label = Collapse All Folders
echo "folder-collapse-all-folders ="       >> localization/hu/messenger/messenger.ftl
echo "    .label = Összes mappa becsukása" >> localization/hu/messenger/messenger.ftl

# Strings for Feed Account creation (taken directly from XX/mail/messenger/accountSettings.ftl)
echo "account-settings-rss-wizard-title = Hírforrásfiók varázsló"        >> localization/hu/messenger/accountSettings.ftl
echo "account-settings-rss-default-account-name = Blogok és hírforrások" >> localization/hu/messenger/accountSettings.ftl

# Strings for the text background colour.
# compose-tool-button-text-background-color =
#   .tooltiptext = Choose color for text background
# compose-tool-button-page-background-color =
#   .tooltiptext = Choose color for page background
echo "compose-tool-button-text-background-color ="         >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "  .tooltiptext = Szöveg háttérszínének kiválasztása" >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "compose-tool-button-page-background-color ="         >> localization/hu/messenger/messengercompose/messengercompose.ftl
echo "  .tooltiptext = Oldal háttérszínének kiválasztása"  >> localization/hu/messenger/messengercompose/messengercompose.ftl
