import '../../../l10n/ui_localized_text.dart';

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/payload.dart';
import '../../../widgets/ducky_script_text.dart';
import '../../../data/services/github_store/models.dart';
import '../../../data/services/github_store/url_parser.dart';
import '../../../state/controllers/payloads_controller.dart';
import '../../../state/controllers/payloads_store_controller.dart';
import '../../../state/providers.dart';
import 'manage_sources_screen.dart';

class PayloadsStoreScreen extends ConsumerStatefulWidget {
  const PayloadsStoreScreen({super.key});

  @override
  ConsumerState<PayloadsStoreScreen> createState() =>
      _PayloadsStoreScreenState();
}

class _PayloadsStoreScreenState extends ConsumerState<PayloadsStoreScreen> {
  final TextEditingController _urlCtrl = TextEditingController();
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();

    // Load last repo from prefs and prefill text field.
    Future.microtask(() async {
      await ref
          .read(payloadsStoreControllerProvider.notifier)
          .loadLastFromPrefs();
      final s = ref.read(payloadsStoreControllerProvider);
      _urlCtrl.text = s.repo?.originalUrl ?? '';

      if (mounted && s.repo != null) {
        ref.read(payloadsStoreControllerProvider.notifier).refresh();
      }
    });
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final state = ref.watch(payloadsStoreControllerProvider);
    final ctrl = ref.read(payloadsStoreControllerProvider.notifier);
    final repo = state.repo;

    return Scaffold(
      appBar: AppBar(
        title: Text(uiText(context, 'Payloads Store')),
        actions: [
          IconButton(
            tooltip: uiText(context, 'Sources'),
            icon: Icon(Icons.bookmarks_outlined),
            onPressed: () => Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => ManageSourcesScreen())),
          ),
          IconButton(
            tooltip: uiText(context, 'Show all (including hidden)'),
            icon: Icon(Icons.visibility),
            onPressed: repo == null
                ? null
                : () async {
                    // toggle persisted flag via controller (notifier-level) using prefs
                    final prefs = await ref.read(prefsStorageProvider.future);
                    final current =
                        (prefs.getString('tapducky.store.showAll') ?? '') ==
                        '1';
                    await prefs.setString(
                      'tapducky.store.showAll',
                      current ? '0' : '1',
                    );
                    // force reload
                    ctrl.refresh();
                  },
          ),
          IconButton(
            tooltip: state.showMedia
                ? uiText(context, 'Hide media')
                : uiText(context, 'Show media'),
            icon: Icon(
              state.showMedia ? Icons.filter_list_off : Icons.filter_list,
            ),
            onPressed: repo == null ? null : () => ctrl.toggleShowMedia(),
          ),
          IconButton(
            tooltip: uiText(context, 'Refresh'),
            icon: Icon(Icons.refresh),
            onPressed: repo == null ? null : () => ctrl.refresh(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (repo != null) {
            await ctrl.refresh();
          }
        },
        child: CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (repo != null)
                      Card(
                        elevation: 0,
                        child: ExpansionTile(
                          title: Text(uiText(context, 'Repository controls')),
                          subtitle: Text(
                            repo.alias?.isNotEmpty == true
                                ? repo.alias!
                                : repo.originalUrl,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          children: [
                            _HeaderCard(
                              urlCtrl: _urlCtrl,
                              repo: repo,
                              sources: state.sources,
                              onBrowse: () => _handleBrowse(context, ctrl),
                              onAdd: () => _handleAddSource(context, ctrl),
                              onOpenSourcePicker: () =>
                                  _showSourcePicker(context),
                              onClear: () {
                                _urlCtrl.clear();
                                ctrl.setUrl('');
                              },
                            ),
                          ],
                        ),
                      )
                    else
                      _HeaderCard(
                        urlCtrl: _urlCtrl,
                        repo: repo,
                        sources: state.sources,
                        onBrowse: () => _handleBrowse(context, ctrl),
                        onAdd: () => _handleAddSource(context, ctrl),
                        onOpenSourcePicker: () => _showSourcePicker(context),
                        onClear: () {
                          _urlCtrl.clear();
                          ctrl.setUrl('');
                        },
                      ),
                    SizedBox(height: 12),
                    if (repo != null) ...[
                      _PathAndSearchBar(
                        theme: theme,
                        currentPath: state.currentPath,
                        canNavigateUp: state.currentPath.isNotEmpty,
                        searchCtrl: _searchCtrl,
                        onSearchChanged: (v) => ctrl.setSearch(v),
                        onNavigateUp: () => ctrl.navigateUp(),
                      ),
                      SizedBox(height: 10),
                    ],
                  ],
                ),
              ),
            ),

            // Listing
            SliverFillRemaining(
              hasScrollBody: true,
              child: repo == null
                  ? _EmptyRepoState(
                      onPasteExample: () {
                        _urlCtrl.text =
                            'https://github.com/aleff-github/my-flipper-shits';
                      },
                    )
                  : state.listing.when(
                      loading: () => Center(child: CircularProgressIndicator()),
                      error: (e, _) => _ErrorView(error: e.toString()),
                      data: (items) {
                        final q = state.searchQuery.trim().toLowerCase();
                        final filtered = q.isEmpty
                            ? items
                            : items
                                  .where(
                                    (it) => it.name.toLowerCase().contains(q),
                                  )
                                  .toList();

                        if (filtered.isEmpty) {
                          return _EmptyList();
                        }

                        // Better scan UX: folders first, then files
                        final dirs = filtered
                            .where((e) => e.type == RepoItemType.dir)
                            .toList();
                        final files = filtered
                            .where((e) => e.type == RepoItemType.file)
                            .toList();

                        return ListView(
                          padding: EdgeInsets.only(bottom: 16),
                          children: [
                            if (dirs.isNotEmpty) ...[
                              _SectionHeader(
                                title: uiText(context, 'Folders'),
                                count: dirs.length,
                              ),
                              ...dirs.map(
                                (it) => _RepoItemTile(
                                  item: it,
                                  subtitle: it.path,
                                  onTap: () => ctrl.navigateInto(it),
                                ),
                              ),
                              Divider(height: 16),
                            ],
                            if (files.isNotEmpty) ...[
                              _SectionHeader(
                                title: uiText(context, 'Files'),
                                count: files.length,
                              ),
                              ...files.map(
                                (it) => _RepoItemTile(
                                  item: it,
                                  subtitle:
                                      '${_fileStatus(context, it.name)} · ${it.path}',
                                  onTap: () => Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          _FilePreviewScreen(itemPath: it.path),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleBrowse(
    BuildContext context,
    PayloadsStoreController ctrl,
  ) async {
    final url = _urlCtrl.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'Paste a GitHub URL first')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    ctrl.setUrl(url);
    FocusScope.of(context).unfocus();
  }

  Future<void> _handleAddSource(
    BuildContext context,
    PayloadsStoreController ctrl,
  ) async {
    final url = _urlCtrl.text.trim();
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'Paste a GitHub URL first')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final parsed = parseGitHubUrl(url);
    if (parsed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            uiText(context, 'Invalid GitHub URL. Expected repo or folder URL.'),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await ctrl.addSource(parsed);

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'Source added')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showSourcePicker(BuildContext context) async {
    final state = ref.read(payloadsStoreControllerProvider);
    final ctrl = ref.read(payloadsStoreControllerProvider.notifier);

    final sources = state.sources;
    if (sources.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'No sources saved yet')),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final chosen = await showModalBottomSheet<RepoRef>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        uiText(context, 'Choose source'),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: uiText(context, 'Manage'),
                      onPressed: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ManageSourcesScreen(),
                          ),
                        );
                      },
                      icon: Icon(Icons.settings_outlined),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: sources.length,
                    separatorBuilder: (_, __) => Divider(height: 1),
                    itemBuilder: (context, i) {
                      final r = sources[i];
                      final label = r.alias?.trim().isNotEmpty == true
                          ? r.alias!.trim()
                          : '${r.owner}/${r.repo}';
                      return ListTile(
                        leading: Icon(Icons.source_outlined),
                        title: Text(label, overflow: TextOverflow.ellipsis),
                        subtitle: Text(
                          r.originalUrl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => Navigator.of(context).pop(r),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen != null) {
      _urlCtrl.text = chosen.originalUrl;
      ctrl.setUrl(chosen.originalUrl);
    }
  }
}

class _HeaderCard extends StatelessWidget {
  final TextEditingController urlCtrl;
  final RepoRef? repo;
  final List<RepoRef> sources;
  final VoidCallback onBrowse;
  final VoidCallback onAdd;
  final VoidCallback onOpenSourcePicker;
  final VoidCallback onClear;

  const _HeaderCard({
    required this.urlCtrl,
    required this.repo,
    required this.sources,
    required this.onBrowse,
    required this.onAdd,
    required this.onOpenSourcePicker,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final repoLabel = repo == null
        ? uiText(context, 'No repo selected')
        : (repo!.alias?.trim().isNotEmpty == true
              ? repo!.alias!.trim()
              : '${repo!.owner}/${repo!.repo}');

    final repoSub = repo == null
        ? uiText(context, 'Paste a URL, browse, then import payloads.')
        : repo!.originalUrl;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.55),
      child: Padding(
        padding: EdgeInsets.fromLTRB(14, 14, 14, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.storefront_outlined,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        repoLabel,
                        style: theme.textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 2),
                      Text(
                        repoSub,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                IconButton(
                  tooltip: uiText(context, 'Pick from saved sources'),
                  onPressed: sources.isEmpty ? null : onOpenSourcePicker,
                  icon: Icon(Icons.keyboard_arrow_down),
                ),
              ],
            ),
            SizedBox(height: 12),
            TextField(
              controller: urlCtrl,
              textInputAction: TextInputAction.go,
              autocorrect: false,
              enableSuggestions: false,
              decoration: InputDecoration(
                labelText: uiText(context, 'GitHub URL'),
                hintText: uiText(
                  context,
                  'https://github.com/OWNER/REPO[/tree/BRANCH/path]',
                ),
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.link),
                suffixIcon: IconButton(
                  tooltip: uiText(context, 'Clear'),
                  onPressed: onClear,
                  icon: Icon(Icons.clear),
                ),
              ),
              onSubmitted: (_) => onBrowse(),
            ),
            SizedBox(height: 10),
            OverflowBar(
              spacing: 10,
              overflowSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: onBrowse,
                  icon: Icon(Icons.search),
                  label: Text(uiText(context, 'Browse')),
                ),
                OutlinedButton.icon(
                  onPressed: onAdd,
                  icon: Icon(Icons.bookmark_add_outlined),
                  label: Text(uiText(context, 'Save source')),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PathAndSearchBar extends StatelessWidget {
  final ThemeData theme;
  final String currentPath;
  final bool canNavigateUp;
  final TextEditingController searchCtrl;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onNavigateUp;

  const _PathAndSearchBar({
    required this.theme,
    required this.currentPath,
    required this.canNavigateUp,
    required this.searchCtrl,
    required this.onSearchChanged,
    required this.onNavigateUp,
  });

  @override
  Widget build(BuildContext context) {
    final cs = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (currentPath.isNotEmpty)
          Row(
            children: [
              Icon(Icons.folder_open, size: 18, color: cs.onSurfaceVariant),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  currentPath,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: uiText(context, 'Up one folder'),
                onPressed: canNavigateUp ? onNavigateUp : null,
                icon: Icon(Icons.arrow_upward),
              ),
            ],
          )
        else
          Row(
            children: [
              Icon(Icons.home_outlined, size: 18, color: cs.onSurfaceVariant),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  uiText(context, 'Repository root'),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ),
              IconButton(
                tooltip: uiText(context, 'Up one folder'),
                onPressed: null,
                icon: Icon(Icons.arrow_upward),
              ),
            ],
          ),
        SizedBox(height: 10),
        TextField(
          controller: searchCtrl,
          onChanged: onSearchChanged,
          decoration: InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: uiText(context, 'Search files and folders'),
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ],
    );
  }
}

class _RepoItemTile extends StatelessWidget {
  final RepoItem item;
  final String subtitle;
  final VoidCallback onTap;

  const _RepoItemTile({
    required this.item,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDir = item.type == RepoItemType.dir;
    final icon = isDir ? Icons.folder_outlined : Icons.description_outlined;

    return ListTile(
      leading: Icon(icon),
      title: Tooltip(
        message: item.name,
        excludeFromSemantics: true,
        child: Text(item.name, maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;

  const _SectionHeader({required this.title, required this.count});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 10, 16, 8),
      child: Row(
        children: [
          Text(title, style: theme.textTheme.labelLarge),
          SizedBox(width: 8),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '$count',
              style: theme.textTheme.labelSmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _fileStatus(BuildContext context, String fileName) {
  final lower = fileName.toLowerCase();
  final dot = lower.lastIndexOf('.');
  final ext = dot >= 0 ? lower.substring(dot) : '';
  if (ext == '.ino') return uiText(context, 'Importable · Converted');
  if (['.json', '.txt', '.duck'].contains(ext) ||
      (ext.isEmpty && ['duck', 'payload', 'script'].any(lower.contains))) {
    return uiText(context, 'Importable');
  }
  return uiText(context, 'Not supported');
}

class _EmptyRepoState extends StatelessWidget {
  final VoidCallback onPasteExample;
  const _EmptyRepoState({required this.onPasteExample});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.explore_outlined,
              size: 56,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            SizedBox(height: 12),
            Text(
              uiText(context, 'Browse a GitHub repository'),
              style: theme.textTheme.titleMedium,
            ),
            SizedBox(height: 6),
            Text(
              uiText(
                context,
                'Paste a repo or folder URL, browse files, and import supported payload formats.',
              ),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onPasteExample,
              icon: Icon(Icons.content_paste_outlined),
              label: Text(uiText(context, 'Paste example URL')),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyList extends StatelessWidget {
  const _EmptyList();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Text(uiText(context, 'No matching files or folders')),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String error;
  const _ErrorView({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 48),
            SizedBox(height: 12),
            Text(
              uiText(context, 'Failed to load'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            SizedBox(height: 8),
            Text(uiText(context, error), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _IssuesList extends StatelessWidget {
  final List<PreviewIssue> issues;
  const _IssuesList({required this.issues});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    const maxShow = 6;
    final toShow = issues.take(maxShow).toList();

    return Column(
      children: [
        for (final i in toShow)
          Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  i.severity == 'error'
                      ? Icons.error_outline
                      : Icons.warning_amber_rounded,
                  size: 16,
                  color: i.severity == 'error' ? cs.error : cs.tertiary,
                ),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    uiText(
                      context,
                      'Line ${i.line}: ${uiText(context, i.message)}',
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (issues.length > maxShow)
          Padding(
            padding: EdgeInsets.only(top: 6),
            child: Text(
              uiText(context, '+${issues.length - maxShow} more…'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _FilePreviewScreen extends ConsumerStatefulWidget {
  final String itemPath;
  const _FilePreviewScreen({required this.itemPath});

  @override
  ConsumerState<_FilePreviewScreen> createState() => _FilePreviewScreenState();
}

class _FilePreviewScreenState extends ConsumerState<_FilePreviewScreen> {
  bool _wrap = true;
  (RepoRef, String)? _previewKey;
  Future<FilePreview>? _preview;

  Widget _codeView(
    BuildContext context,
    String text, {
    bool duckyScript = true,
  }) {
    final code = duckyScript
        ? DuckyScriptText(text, selectable: true)
        : SelectableText(text, style: TextStyle(fontFamily: 'monospace'));
    final body = SingleChildScrollView(child: code);
    if (_wrap) return body;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: MediaQuery.sizeOf(context).width),
        child: body,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ref.watch(payloadsStoreControllerProvider);
    final repo = store.repo;

    if (repo == null) {
      return Scaffold(
        body: Center(child: Text(uiText(context, 'No repository selected'))),
      );
    }

    final key = (repo, widget.itemPath);
    if (_previewKey != key) {
      _previewKey = key;
      _preview = ref
          .read(githubStoreServiceProvider)
          .fetchFilePreview(repo, widget.itemPath);
    }

    return FutureBuilder<FilePreview>(
      future: _preview,
      builder: (context, snap) {
        final theme = Theme.of(context);

        if (snap.connectionState != ConnectionState.done) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.itemPath.split('/').last)),
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snap.hasError) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.itemPath.split('/').last)),
            body: _ErrorView(error: snap.error.toString()),
          );
        }

        if (!snap.hasData) {
          return Scaffold(
            appBar: AppBar(title: Text(widget.itemPath.split('/').last)),
            body: _ErrorView(error: uiText(context, 'No preview data')),
          );
        }

        final preview = snap.data!;
        final isPayloadJson =
            preview.detectedFormat == DetectedFormat.payloadJson;
        final script = isPayloadJson
            ? (jsonDecode(preview.text) as Map<String, dynamic>)['script']
                  as String
            : preview.text;
        final original = isPayloadJson ? preview.text : preview.originalText;
        final tabCount = original == null ? 1 : 2;
        final path = preview.path.toLowerCase();
        final isDucky =
            preview.detectedFormat != DetectedFormat.unknown ||
            path.endsWith('.duck') ||
            path.endsWith('.ducky') ||
            path.endsWith('.txt');

        return DefaultTabController(
          length: tabCount,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                widget.itemPath.split('/').last,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              actions: [
                IconButton(
                  tooltip: _wrap
                      ? uiText(context, 'Disable wrap')
                      : uiText(context, 'Enable wrap'),
                  onPressed: () => setState(() => _wrap = !_wrap),
                  icon: Icon(_wrap ? Icons.wrap_text : Icons.swap_horiz),
                ),
                if (original != null)
                  PopupMenuButton<bool>(
                    tooltip: uiText(context, 'Copy script'),
                    onSelected: (copyOriginal) async {
                      await Clipboard.setData(
                        ClipboardData(text: copyOriginal ? original : script),
                      );
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              uiText(
                                context,
                                copyOriginal
                                    ? 'Original copied'
                                    : 'Script copied',
                              ),
                            ),
                          ),
                        );
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: false,
                        child: Text(uiText(context, 'Copy script')),
                      ),
                      PopupMenuItem(
                        value: true,
                        child: Text(
                          uiText(
                            context,
                            isPayloadJson ? 'Copy JSON' : 'Copy original',
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
              bottom: original != null
                  ? TabBar(
                      tabs: [
                        Tab(
                          text: uiText(
                            context,
                            isPayloadJson ? 'Script' : 'Converted',
                          ),
                        ),
                        Tab(
                          text: uiText(
                            context,
                            isPayloadJson ? 'JSON' : 'Original',
                          ),
                        ),
                      ],
                    )
                  : null,
            ),
            body: Column(
              children: [
                if (preview.supportReason != null)
                  Padding(
                    padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
                    child: Row(
                      children: [
                        Icon(
                          Icons.auto_awesome,
                          size: 16,
                          color: theme.colorScheme.tertiary,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            preview.supportReason!,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  child: Container(
                    padding: EdgeInsets.all(12),
                    color: theme.colorScheme.surfaceVariant.withOpacity(0.4),
                    child: original != null
                        ? TabBarView(
                            children: [
                              _codeView(context, script),
                              _codeView(context, original, duckyScript: false),
                            ],
                          )
                        : _codeView(context, script, duckyScript: isDucky),
                  ),
                ),

                Padding(
                  padding: EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (preview.issues.isNotEmpty) ...[
                        TextButton(
                          onPressed: () => showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(
                                uiText(context, 'Validation summary'),
                              ),
                              scrollable: true,
                              content: _IssuesList(issues: preview.issues),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: Text(uiText(context, 'Close')),
                                ),
                              ],
                            ),
                          ),
                          child: Text(
                            uiText(
                              context,
                              'Validation issues (${preview.issues.length})',
                            ),
                          ),
                        ),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: preview.isSupported
                                ? FilledButton.icon(
                                    icon: Icon(Icons.download),
                                    label: Text(uiText(context, 'Import')),
                                    onPressed: () async {
                                      await _importPreview(
                                        context,
                                        ref,
                                        preview,
                                        repo,
                                      );
                                    },
                                  )
                                : OutlinedButton.icon(
                                    onPressed: null,
                                    icon: Icon(Icons.block),
                                    label: Text(
                                      uiText(context, 'Not supported'),
                                    ),
                                  ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _importPreview(
    BuildContext context,
    WidgetRef ref,
    FilePreview preview,
    RepoRef repo,
  ) async {
    try {
      if (preview.detectedFormat == DetectedFormat.payloadJson) {
        final obj = jsonDecode(preview.text) as Map<String, dynamic>;
        final payload = Payload.fromJson(obj);
        await ref.read(payloadsControllerProvider.notifier).importMany([
          payload,
        ]);
      } else if (preview.detectedFormat == DetectedFormat.ducky) {
        final name = preview.name.replaceAll(RegExp(r'\.[^.]+$'), '');
        final org = repo.owner;
        final repoName = repo.repo;
        final orgTag = (org.isNotEmpty ? org : repoName);
        final trimmed = orgTag.length <= 10 ? orgTag : orgTag.substring(0, 10);

        final draft = Payload(
          id: '',
          name: name.isEmpty ? 'Imported Ducky Script' : name,
          description:
              'Imported from ${repo.owner}/${repo.repo} • source: ${preview.name}',
          script: preview.text,
          tags: [
            'imported',
            'github',
            trimmed,
            if (preview.wasConverted) 'ino',
          ],
          parameters: [],
          isBuiltin: false,
        );

        await ref.read(payloadsControllerProvider.notifier).create(draft);
      } else {
        throw Exception(uiText(context, 'Unsupported format'));
      }

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(uiText(context, 'Imported successfully')),
            behavior: SnackBarBehavior.floating,
          ),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(uiText(context, 'Import failed: $e')),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}
