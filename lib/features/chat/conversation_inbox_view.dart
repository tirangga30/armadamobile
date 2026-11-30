import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../core/config/theme.dart';
import '../../data/models/chat_model.dart';
import '../../data/repositories/armada_api_service.dart';
import '../../providers/auth_provider.dart';
import '../../core/network/dio_client.dart';
import '../../core/storage/secure_storage_service.dart';
import 'chat_conversation_view.dart';

class ConversationInboxView extends StatefulWidget {
  final ArmadaApiService? apiService;
  final List<ConversationModel>? initialConversations;

  const ConversationInboxView({
    super.key,
    this.apiService,
    this.initialConversations,
  });

  @override
  State<ConversationInboxView> createState() => _ConversationInboxViewState();
}

class _ConversationInboxViewState extends State<ConversationInboxView> {
  ArmadaApiService? _apiService;
  List<ConversationModel> _conversations = [];
  bool _isLoading = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initialized = true;
      if (widget.apiService != null) {
        _apiService = widget.apiService;
      } else {
        try {
          _apiService = context.read<ArmadaApiService>();
        } catch (_) {
          _apiService = ArmadaApiService(client: DioClient(storageService: SecureStorageService()));
        }
      }
      if (widget.initialConversations != null) {
        _conversations = List.from(widget.initialConversations!);
        _isLoading = false;
      } else {
        _loadConversations();
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _apiService = widget.apiService;
  }

  Future<void> _loadConversations() async {
    setState(() => _isLoading = true);
    try {
      final api = _apiService ?? widget.apiService ?? ArmadaApiService(client: DioClient(storageService: SecureStorageService()));
      final res = await api.getConversations();
      if (mounted) {
        setState(() {
          _conversations = res;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatTimestamp(DateTime? dt) {
    if (dt == null) return '';
    final now = DateTime.now();
    if (dt.day == now.day && dt.month == now.month && dt.year == now.year) {
      final h = dt.hour.toString().padLeft(2, '0');
      final m = dt.minute.toString().padLeft(2, '0');
      return '$h:$m';
    }
    return '${dt.day}/${dt.month}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg(context),
      appBar: AppBar(
        backgroundColor: AppTheme.cardBg(context),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pesan & Obrolan',
              style: GoogleFonts.plusJakartaSans(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: AppTheme.textMain(context),
              ),
            ),
            Text(
              'Terenkripsi E2EE',
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                color: AppTheme.statusSuccess,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadConversations,
              child: _conversations.isEmpty
                  ? ListView(
                      children: [
                        SizedBox(height: MediaQuery.of(context).size.height * 0.3),
                        Center(
                          child: Column(
                            children: [
                              const Icon(
                                Icons.mark_chat_read_outlined,
                                size: 54,
                                color: Color(0xFF94A3B8),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Belum ada obrolan aktif',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Semua percakapan aman terenkripsi ujung-ke-ujung.',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 12,
                                  color: AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      itemCount: _conversations.length,
                      itemBuilder: (context, idx) {
                        final conv = _conversations[idx];
                        String name = conv.driverName ?? 'Driver Armada';
                        try {
                          final user = context.read<AuthProvider>().user;
                          if (user?.role.toUpperCase() == 'DRIVER') {
                            name = conv.ownerName ?? 'Owner Dispatcher';
                          }
                        } catch (_) {}
                        final plate = conv.plateNumber;
                        final lastMsg = conv.lastMessagePreview ?? 'Ketuk untuk membuka chat';

                        return Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          decoration: BoxDecoration(
                            color: AppTheme.cardBg(context),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppTheme.borderColor(context)),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(12),
                            child: ListTile(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ChatConversationView(conversation: conv),
                                  ),
                                );
                              },
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                              title: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Text(
                                      name,
                                      style: GoogleFonts.plusJakartaSans(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                        color: AppTheme.textMain(context),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  Text(
                                    _formatTimestamp(conv.lastMessageAt),
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 11,
                                      color: AppTheme.textSub(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        plate != null ? '$plate • $lastMsg' : lastMsg,
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 12,
                                          color: AppTheme.textSub(context),
                                          fontWeight: conv.unreadCount > 0
                                              ? FontWeight.w700
                                              : FontWeight.w400,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    if (conv.unreadCount > 0)
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppTheme.primaryBlue,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '${conv.unreadCount}',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
            ),
    );
  }
}
