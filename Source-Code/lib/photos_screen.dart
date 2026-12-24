import 'package:flutter/material.dart';
import 'app_state.dart';
import 'models.dart';
import 'photo_picker.dart';
import 'widgets.dart';

/// Before-and-after grooming photo gallery, upload and comparison view.
/// Photos are associated with a pet and optionally a booking, and stored
/// offline in the local database.
class GroomingPhotosScreen extends StatefulWidget {
  final AppState state;
  final String? initialPetId;
  final String? initialBookingId;
  const GroomingPhotosScreen({
    super.key,
    required this.state,
    this.initialPetId,
    this.initialBookingId,
  });

  @override
  State<GroomingPhotosScreen> createState() => _GroomingPhotosScreenState();
}

class _GroomingPhotosScreenState extends State<GroomingPhotosScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  late String _petId;
  String? _bookingId;
  PhotoStage _stage = PhotoStage.before;
  bool _uploading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 3, vsync: this);
    _petId = widget.initialPetId ??
        (widget.state.pets.isNotEmpty ? widget.state.pets.first.id : '');
    _bookingId = widget.initialBookingId;
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _upload() async {
    if (_petId.isEmpty) {
      setState(() => _error = 'Add a pet before uploading photos.');
      return;
    }
    setState(() => _uploading = true);
    final data = await pickPhotoData();
    if (!mounted) return;
    if (data == null) {
      setState(() {
        _uploading = false;
        _error = 'No photo selected.';
      });
      return;
    }
    await widget.state.addPhoto(GroomPhoto(
      id: widget.state.generateId('ph'),
      petId: _petId,
      bookingId: _bookingId,
      stage: _stage,
      imageData: data,
      caption: '${_stage.label} grooming photo',
      createdAt: DateTime.now(),
    ));
    setState(() {
      _uploading = false;
      _error = null;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_stage.label} photo saved offline')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final photos = widget.initialBookingId != null
        ? widget.state.photosForBooking(widget.initialBookingId!)
        : _petId.isEmpty
            ? widget.state.photos
            : widget.state.photosForPet(_petId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Grooming photos'),
        bottom: TabBar(
          controller: _tabs,
          tabs: const [
            Tab(text: 'Gallery'),
            Tab(text: 'Compare'),
            Tab(text: 'Upload'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _GalleryTab(
            photos: photos,
            state: widget.state,
            onUpload: () => _tabs.animateTo(2),
          ),
          _CompareTab(photos: photos, state: widget.state),
          _UploadTab(
            state: widget.state,
            petId: _petId,
            bookingId: _bookingId,
            stage: _stage,
            uploading: _uploading,
            error: _error,
            onPetChanged: (v) => setState(() => _petId = v),
            onStageChanged: (v) => setState(() => _stage = v),
            onUpload: _upload,
          ),
        ],
      ),
    );
  }
}

class _GalleryTab extends StatelessWidget {
  final List<GroomPhoto> photos;
  final AppState state;
  final VoidCallback onUpload;
  const _GalleryTab({
    required this.photos,
    required this.state,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    if (photos.isEmpty) {
      return EmptyState(
        icon: Icons.photo_library_outlined,
        title: 'No grooming photos yet',
        message: 'Upload before-and-after photos to build a visual grooming diary.',
        action: FilledButton.icon(
            onPressed: onUpload,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: const Text('Upload a photo')),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: photos.length,
      itemBuilder: (context, i) {
        final p = photos[i];
        return GroomCard(
          padding: const EdgeInsets.all(8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: GroomPhotoImage(imageData: p.imageData),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  GroomPill(
                    label:
                        '${p.stage.label}${p.isSample ? ' · sample' : ''}',
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 18),
                    tooltip: 'Delete photo',
                    onPressed: () => state.deletePhoto(p.id),
                  ),
                ],
              ),
              Text(
                '${state.petNameFor(p.petId)} · ${formatDate(p.createdAt)}',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CompareTab extends StatelessWidget {
  final List<GroomPhoto> photos;
  final AppState state;
  const _CompareTab({required this.photos, required this.state});

  @override
  Widget build(BuildContext context) {
    final before = photos.where((p) => p.stage == PhotoStage.before).toList();
    final after = photos.where((p) => p.stage == PhotoStage.after).toList();
    if (before.isEmpty && after.isEmpty) {
      return const EmptyState(
        icon: Icons.compare_arrows,
        title: 'Nothing to compare yet',
        message: 'Upload both a before and an after photo to see the difference.',
      );
    }
    final b = before.firstOrNull;
    final a = after.firstOrNull;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const GroomPill(
            label: 'Side-by-side comparison · sample images are labelled'),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _ComparePanel(
                title: 'Before',
                photo: b,
                state: state,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _ComparePanel(
                title: 'After',
                photo: a,
                state: state,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (b != null && a != null)
          GroomCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Same pet, same session',
                    style: Theme.of(context).textTheme.titleSmall),
                const SizedBox(height: 6),
                Text(
                  '${state.petNameFor(b.petId)} · Before ${formatDate(b.createdAt)} → After ${formatDate(a.createdAt)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ComparePanel extends StatelessWidget {
  final String title;
  final GroomPhoto? photo;
  final AppState state;
  const _ComparePanel({
    required this.title,
    required this.photo,
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    return GroomCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleSmall),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 1,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: photo == null
                  ? Container(
                      color: Theme.of(context).colorScheme.surfaceContainerHighest,
                      child: const Center(
                          child: Icon(Icons.image_outlined, size: 32)),
                    )
                  : GroomPhotoImage(imageData: photo!.imageData),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            photo == null
                ? 'No photo uploaded'
                : '${state.petNameFor(photo!.petId)}${photo!.isSample ? ' (sample)' : ''}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _UploadTab extends StatelessWidget {
  final AppState state;
  final String petId;
  final String? bookingId;
  final PhotoStage stage;
  final bool uploading;
  final String? error;
  final ValueChanged<String> onPetChanged;
  final ValueChanged<PhotoStage> onStageChanged;
  final VoidCallback onUpload;
  const _UploadTab({
    required this.state,
    required this.petId,
    required this.bookingId,
    required this.stage,
    required this.uploading,
    required this.error,
    required this.onPetChanged,
    required this.onStageChanged,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SectionHeader(
          title: 'Upload grooming photos',
          subtitle: 'Stored on this device and linked to a pet and booking',
        ),
        const SizedBox(height: 16),
        if (state.pets.isEmpty)
          const EmptyState(
            icon: Icons.pets,
            title: 'Add a pet first',
            message: 'Photos must be associated with a pet profile.',
          )
        else ...[
          DropdownButtonFormField<String>(
            initialValue: petId,
            decoration: const InputDecoration(labelText: 'Pet'),
            items: state.pets
                .map((p) => DropdownMenuItem(
                      value: p.id, child: Text('${p.name} · ${p.breed}')))
                .toList(),
            onChanged: (v) => onPetChanged(v ?? petId),
          ),
          const SizedBox(height: 14),
          const Text('Photo stage'),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: ChoiceChip(
                  label: const Text('Before'),
                  selected: stage == PhotoStage.before,
                  onSelected: (_) => onStageChanged(PhotoStage.before),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ChoiceChip(
                  label: const Text('After'),
                  selected: stage == PhotoStage.after,
                  onSelected: (_) => onStageChanged(PhotoStage.after),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (bookingId != null)
            GroomPill(
                label: 'Linked to booking $bookingId', icon: Icons.link),
          if (error != null) ...[
            const SizedBox(height: 10),
            Text(error!,
                style: const TextStyle(
                    color: Color(0xFFC2394B), fontWeight: FontWeight.w700)),
          ],
          const SizedBox(height: 18),
          GroomPrimaryButton(
            label: 'Choose photo from gallery',
            icon: Icons.add_a_photo_outlined,
            loading: uploading,
            onPressed: onUpload,
          ),
          const SizedBox(height: 10),
          Text(
            'Photos are compressed and saved locally. No image leaves your device.',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ],
    );
  }
}
