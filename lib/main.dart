// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'auth_gate.dart';
import 'data/app_store.dart';
import 'data/models.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final supabaseUrl = const String.fromEnvironment('SUPABASE_URL');
  final supabasePublishableKey =
      const String.fromEnvironment('SUPABASE_ANON_KEY');
  SupabaseClient? client;

  if (supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty) {
    await Supabase.initialize(
      url: supabaseUrl,
      publishableKey: supabasePublishableKey,
    );
    client = Supabase.instance.client;
  }

  runApp(AnimeGenerationApp(client: client));
}

Future<void> _runStoreAction(
  BuildContext context,
  Future<void> Function() action,
) async {
  try {
    await action();
  } on AuthException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    }
  } on PostgrestException catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Falha ao salvar: ${error.message}')),
      );
    }
  } on Exception catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível concluir: $error')),
      );
    }
  }
}

class AnimeGenerationApp extends StatelessWidget {
  const AnimeGenerationApp({this.client, super.key});

  final SupabaseClient? client;

  @override
  Widget build(BuildContext context) {
    const blue = Color(0xFF3B82F6);
    return MaterialApp(
      title: 'Anime Generation',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: blue,
          brightness: Brightness.dark,
          surface: const Color(0xFF111827),
        ),
        scaffoldBackgroundColor: const Color(0xFF080B12),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF080B12),
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: const Color(0xFF111827),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFF263244)),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF111827),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF263244)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF263244)),
          ),
        ),
      ),
      home: client == null
          ? const BackendSetupScreen()
          : AuthGate(
              client: client!,
              appBuilder: (store) => AppShell(store: store),
            ),
    );
  }
}

class AppShell extends StatefulWidget {
  const AppShell({required this.store, super.key});

  final AppStore store;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;
  bool _isLoading = true;

  static const _destinations = <NavigationDestination>[
    NavigationDestination(
      icon: Icon(Icons.home_outlined),
      selectedIcon: Icon(Icons.home),
      label: 'Início',
    ),
    NavigationDestination(
      icon: Icon(Icons.movie_outlined),
      selectedIcon: Icon(Icons.movie),
      label: 'Animes',
    ),
    NavigationDestination(
      icon: Icon(Icons.menu_book_outlined),
      selectedIcon: Icon(Icons.menu_book),
      label: 'Mangás',
    ),
    NavigationDestination(
      icon: Icon(Icons.leaderboard_outlined),
      selectedIcon: Icon(Icons.leaderboard),
      label: 'Tier List',
    ),
    NavigationDestination(
      icon: Icon(Icons.person_outline),
      selectedIcon: Icon(Icons.person),
      label: 'Perfil',
    ),
  ];

  @override
  void initState() {
    super.initState();
    widget.store.load().whenComplete(() {
      if (mounted) setState(() => _isLoading = false);
    });
  }

  Widget _selectedScreen() {
    return switch (_selectedIndex) {
      0 => HomeScreen(
          store: widget.store,
          onOpenCatalog: (index) => setState(() => _selectedIndex = index),
        ),
      1 => CatalogScreen(store: widget.store, type: MediaType.anime),
      2 => CatalogScreen(store: widget.store, type: MediaType.manga),
      3 => TierListScreen(store: widget.store),
      _ => ProfileScreen(store: widget.store),
    };
  }

  Future<void> _addEntry() async {
    final type = _selectedIndex == 1 ? MediaType.anime : MediaType.manga;
    final title = await showDialog<String>(
      context: context,
      builder: (context) => AddEntryDialog(type: type),
    );
    if (title == null || !mounted) return;
    await _runStoreAction(context, () async {
      final success = await widget.store.addEntry(title, type);
      if (!success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Informe um título novo e válido.')),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 850;
    final canAdd = _selectedIndex == 1 || _selectedIndex == 2;

    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (widget.store.loadError != null) {
      return Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.cloud_off_outlined, size: 44),
                const SizedBox(height: 12),
                const Text('Não foi possível carregar seus dados.'),
                const SizedBox(height: 8),
                Text(
                  widget.store.loadError!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () async {
                    setState(() => _isLoading = true);
                    await widget.store.load();
                    if (mounted) setState(() => _isLoading = false);
                  },
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.auto_awesome, color: Color(0xFF60A5FA), size: 22),
            SizedBox(width: 10),
            Text('Anime Generation'),
          ],
        ),
        actions: [
          if (canAdd)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: IconButton.filledTonal(
                tooltip: 'Adicionar título',
                onPressed: _addEntry,
                icon: const Icon(Icons.add),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: isWide
            ? Row(
                children: [
                  NavigationRail(
                    selectedIndex: _selectedIndex,
                    onDestinationSelected: (index) =>
                        setState(() => _selectedIndex = index),
                    labelType: NavigationRailLabelType.all,
                    destinations: _destinations
                        .map(
                          (destination) => NavigationRailDestination(
                            icon: destination.icon,
                            selectedIcon: destination.selectedIcon,
                            label: Text(destination.label),
                          ),
                        )
                        .toList(),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(child: _selectedScreen()),
                ],
              )
            : _selectedScreen(),
      ),
      bottomNavigationBar: isWide
          ? null
          : NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: _destinations,
            ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    required this.store,
    required this.onOpenCatalog,
    super.key,
  });

  final AppStore store;
  final ValueChanged<int> onOpenCatalog;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final myEntries = store.entries.where((entry) => entry.isInMyList);
        final animeCount =
            myEntries.where((entry) => entry.type == MediaType.anime).length;
        final mangaCount =
            myEntries.where((entry) => entry.type == MediaType.manga).length;
        final favorites = myEntries.where((entry) => entry.isFavorite).length;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Seu espaço para animes e mangás',
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Organize os títulos que você acompanha e monte suas próprias listas.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.white70,
                  ),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, color: Color(0xFF60A5FA)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Sua lista, seu perfil e suas interações são salvos na sua conta.',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 740 ? 3 : 1;
                final cardWidth =
                    columns == 1 ? constraints.maxWidth : (constraints.maxWidth - 24) / 3;
                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    _StatCard(
                      width: cardWidth,
                      label: 'Animes',
                      value: animeCount.toString(),
                      icon: Icons.movie_outlined,
                    ),
                    _StatCard(
                      width: cardWidth,
                      label: 'Mangás',
                      value: mangaCount.toString(),
                      icon: Icons.menu_book_outlined,
                    ),
                    _StatCard(
                      width: cardWidth,
                      label: 'Favoritos',
                      value: favorites.toString(),
                      icon: Icons.favorite_border,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            Text(
              'Comece por aqui',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 12),
            _QuickAction(
              title: 'Meu catálogo de animes',
              subtitle: 'Adicione títulos para organizar o que acompanha.',
              icon: Icons.movie_outlined,
              onTap: () => onOpenCatalog(1),
            ),
            const SizedBox(height: 10),
            _QuickAction(
              title: 'Meu catálogo de mangás',
              subtitle: 'Mantenha seus títulos em uma lista pessoal.',
              icon: Icons.menu_book_outlined,
              onTap: () => onOpenCatalog(2),
            ),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.width,
    required this.label,
    required this.value,
    required this.icon,
  });

  final double width;
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: width,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              Icon(icon, color: const Color(0xFF60A5FA)),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: Theme.of(context).textTheme.headlineSmall),
                  Text(label, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: const Color(0xFF60A5FA)),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({required this.store, required this.type, super.key});

  final AppStore store;
  final MediaType type;

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _query = '';

  Future<void> _deleteEntry(MediaEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remover título'),
        content: Text('Deseja remover "${entry.title}" e seus comentários?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remover'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    await _runStoreAction(context, () => widget.store.deleteEntry(entry));
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.type == MediaType.anime ? 'animes' : 'mangás';
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final entries = widget.store.entries
            .where((entry) => entry.type == widget.type)
            .where(
              (entry) => entry.title.toLowerCase().contains(_query.toLowerCase()),
            )
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.type == MediaType.anime
                        ? 'Catálogo de animes'
                        : 'Catálogo de mangás',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    key: ValueKey('search-${widget.type.name}'),
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Buscar em $label',
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: entries.isEmpty
                  ? _EmptyState(
                      icon: Icons.library_add_outlined,
                      title: _query.isEmpty
                          ? 'Nenhum título encontrado'
                          : 'Nenhum título encontrado',
                      message: _query.isEmpty
                          ? 'Adicione o primeiro título à lista pública.'
                          : 'Tente outra busca ou adicione um novo título.',
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
                      itemCount: entries.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final entry = entries[index];
                        return Card(
                          child: ListTile(
                            title: Text(entry.title),
                            subtitle: Text(
                              entry.tier == null
                                  ? 'Por ${entry.ownerName}'
                                  : 'Por ${entry.ownerName} · Tier ${entry.tier}',
                            ),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF1E3A5F),
                              child: Icon(
                                widget.type == MediaType.anime
                                    ? Icons.movie_outlined
                                    : Icons.menu_book_outlined,
                                color: const Color(0xFF93C5FD),
                              ),
                            ),
                            trailing: entry.isInMyList
                                ? Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        tooltip: entry.isFavorite
                                            ? 'Remover dos favoritos'
                                            : 'Adicionar aos favoritos',
                                        icon: Icon(
                                          entry.isFavorite
                                              ? Icons.favorite
                                              : Icons.favorite_border,
                                          color: entry.isFavorite
                                              ? const Color(0xFF60A5FA)
                                              : null,
                                        ),
                                        onPressed: () => _runStoreAction(
                                          context,
                                          () => widget.store
                                              .toggleFavorite(entry),
                                        ),
                                      ),
                                      PopupMenuButton<String>(
                                        tooltip: 'Opções do título',
                                        onSelected: (value) {
                                          if (value == 'remove') {
                                            _runStoreAction(
                                              context,
                                              () => widget.store
                                                  .setInMyList(entry, false),
                                            );
                                          } else if (value == 'delete') {
                                            _deleteEntry(entry);
                                          }
                                        },
                                        itemBuilder: (context) => [
                                          const PopupMenuItem(
                                            value: 'remove',
                                            child: Text('Remover da minha lista'),
                                          ),
                                          if (entry.ownerId ==
                                              widget.store.user.id)
                                            const PopupMenuItem(
                                              value: 'delete',
                                              child: Text(
                                                'Remover da comunidade',
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  )
                                : IconButton(
                                    tooltip: 'Adicionar à minha lista',
                                    icon: const Icon(Icons.playlist_add),
                                    onPressed: () => _runStoreAction(
                                      context,
                                      () => widget.store.setInMyList(
                                        entry,
                                        true,
                                      ),
                                    ),
                                  ),
                            onTap: () => showDialog<void>(
                              context: context,
                              builder: (_) => EntryDetailsDialog(
                                store: widget.store,
                                entry: entry,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}

class AddEntryDialog extends StatefulWidget {
  const AddEntryDialog({required this.type, super.key});

  final MediaType type;

  @override
  State<AddEntryDialog> createState() => _AddEntryDialogState();
}

class _AddEntryDialogState extends State<AddEntryDialog> {
  final TextEditingController _controller = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final kind = widget.type == MediaType.anime ? 'anime' : 'mangá';
    return AlertDialog(
      title: Text('Adicionar $kind'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: InputDecoration(
          labelText: 'Título',
          errorText: _error,
        ),
        onSubmitted: (_) => _submit(context),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => _submit(context),
          child: const Text('Adicionar'),
        ),
      ],
    );
  }

  void _submit(BuildContext context) {
    final title = _controller.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Informe um título.');
      return;
    }
    Navigator.pop(context, title);
  }
}

class EntryDetailsDialog extends StatefulWidget {
  const EntryDetailsDialog({
    required this.store,
    required this.entry,
    super.key,
  });

  final AppStore store;
  final MediaEntry entry;

  @override
  State<EntryDetailsDialog> createState() => _EntryDetailsDialogState();
}

class _EntryDetailsDialogState extends State<EntryDetailsDialog> {
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final entry = widget.entry;
        return AlertDialog(
          title: Text(entry.title),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    entry.ownerId == widget.store.user.id
                        ? 'Seu título'
                        : 'Adicionado por ${entry.ownerName}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: const Color(0xFF93C5FD),
                        ),
                  ),
                  const SizedBox(height: 18),
                  if (entry.isInMyList) ...[
                    OutlinedButton.icon(
                      onPressed: () => _runStoreAction(
                        context,
                        () => widget.store.setInMyList(entry, false),
                      ),
                      icon: const Icon(Icons.playlist_remove),
                      label: const Text('Remover da minha lista'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: entry.tier ?? '',
                      decoration: const InputDecoration(labelText: 'Tier List'),
                      items: const [
                        DropdownMenuItem(value: '', child: Text('Sem classificação')),
                        DropdownMenuItem(value: 'S', child: Text('Tier S')),
                        DropdownMenuItem(value: 'A', child: Text('Tier A')),
                        DropdownMenuItem(value: 'B', child: Text('Tier B')),
                        DropdownMenuItem(value: 'C', child: Text('Tier C')),
                        DropdownMenuItem(value: 'D', child: Text('Tier D')),
                      ],
                      onChanged: (value) => _runStoreAction(
                        context,
                        () => widget.store.setTier(
                          entry,
                          value == null || value.isEmpty ? null : value,
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => _runStoreAction(
                        context,
                        () => widget.store.toggleFavorite(entry),
                      ),
                      icon: Icon(
                        entry.isFavorite ? Icons.favorite : Icons.favorite_border,
                      ),
                      label: Text(
                        entry.isFavorite ? 'Favorito' : 'Adicionar aos favoritos',
                      ),
                    ),
                  ],
                  if (!entry.isInMyList) ...[
                    FilledButton.icon(
                      onPressed: () => _runStoreAction(
                        context,
                        () => widget.store.setInMyList(entry, true),
                      ),
                      icon: const Icon(Icons.playlist_add),
                      label: const Text('Adicionar à minha lista'),
                    ),
                    const SizedBox(height: 12),
                  ],
                  const Divider(height: 32),
                  Text(
                    'Comentários',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _commentController,
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Escreva um comentário',
                      suffixIcon: IconButton(
                        tooltip: 'Publicar comentário',
                        icon: const Icon(Icons.send),
                        onPressed: () => _runStoreAction(context, _addComment),
                      ),
                    ),
                    onSubmitted: (_) => _runStoreAction(context, _addComment),
                  ),
                  if (entry.comments.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(top: 14),
                      child: Text('Ainda não há comentários neste título.'),
                    )
                  else
                    ...entry.comments.map(
                      (comment) => ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(comment.text),
                        subtitle: Text('Por ${comment.authorName}'),
                        trailing: IconButton(
                          tooltip: comment.isLiked
                              ? 'Remover curtida'
                              : 'Curtir comentário',
                          onPressed: () => _runStoreAction(
                            context,
                            () => widget.store.toggleCommentLike(comment),
                          ),
                          icon: Icon(
                            comment.isLiked
                                ? Icons.thumb_up
                                : Icons.thumb_up_outlined,
                            color: comment.isLiked
                                ? const Color(0xFF60A5FA)
                                : null,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Fechar'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addComment() async {
    await widget.store.addComment(widget.entry, _commentController.text);
    _commentController.clear();
  }
}

class TierListScreen extends StatelessWidget {
  const TierListScreen({required this.store, super.key});

  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final ranked = store.entries
            .where((entry) => entry.isInMyList && entry.tier != null)
            .toList()
          ..sort((a, b) => a.tier!.compareTo(b.tier!));

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Minha Tier List',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Classifique seus títulos no catálogo. Sua lista é sincronizada com sua conta.',
            ),
            const SizedBox(height: 18),
            if (ranked.isEmpty)
              const _EmptyState(
                icon: Icons.leaderboard_outlined,
                title: 'Sua Tier List está vazia',
                message: 'Adicione um título ao catálogo e escolha uma categoria.',
              )
            else
              for (final tier in const ['S', 'A', 'B', 'C', 'D'])
                _TierGroup(
                  tier: tier,
                  entries: ranked.where((entry) => entry.tier == tier).toList(),
                ),
          ],
        );
      },
    );
  }
}

class _TierGroup extends StatelessWidget {
  const _TierGroup({required this.tier, required this.entries});

  final String tier;
  final List<MediaEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tier $tier',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: const Color(0xFF93C5FD),
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            for (final entry in entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(entry.title),
                subtitle: Text(
                  entry.type == MediaType.anime ? 'Anime' : 'Mangá',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.store, super.key});

  final AppStore store;

  Future<void> _editName(BuildContext context) async {
    final controller = TextEditingController(text: store.profileName);
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Editar nome'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Nome de exibição'),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name != null) {
      await _runStoreAction(context, () => store.setProfileName(name));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final myEntries = store.entries.where((entry) => entry.isInMyList);
        final favorites = myEntries.where((entry) => entry.isFavorite).length;
        final ranked = myEntries.where((entry) => entry.tier != null).length;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Meu perfil',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: 18),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const CircleAvatar(
                      radius: 36,
                      backgroundColor: Color(0xFF1E3A5F),
                      child: Icon(
                        Icons.person_outline,
                        size: 36,
                        color: Color(0xFFBFDBFE),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      store.profileName,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(store.user.email ?? 'Conta Anime Generation'),
                    const SizedBox(height: 14),
                    OutlinedButton.icon(
                      onPressed: () => _editName(context),
                      icon: const Icon(Icons.edit_outlined),
                      label: const Text('Personalizar nome'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.favorite_border),
                    title: const Text('Favoritos'),
                    trailing: Text('$favorites'),
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.leaderboard_outlined),
                    title: const Text('Títulos na Tier List'),
                    trailing: Text('$ranked'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Sair da conta'),
                onTap: () => _runStoreAction(
                  context,
                  () => store.client.auth.signOut(),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 44, color: const Color(0xFF60A5FA)),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
