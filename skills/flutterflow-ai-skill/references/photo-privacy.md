# Photos without hidden details

A photo file can say more than the picture shows. This page explains what is hidden in it, how to check it, and how to make a clean copy on the phone before the upload. Read [Photos and notifications](photos-and-notifications.md) first for choosing and saving a photo, and [Custom code](custom-code.md) for how custom actions work.

How this page was checked: on 2026-12-24 we cleaned a made-up photo that contained a place and a camera name. Both were gone afterwards. We also used the page in Chrome and on an iPhone simulator, without an upload. Check one of your own photos too, as described below.

## What is hidden, and why it matters

Phones and cameras write extra details into the file, called **EXIF**: often the date, the time and the phone model, and sometimes the exact place. If other users can open the uploaded file, they can save it and read these details. Somebody who sells a chair and takes the photo at home can give away their home address.

## What FlutterFlow removes

**We do not know of any promise that it removes them.** FlutterFlow's [upload page](https://docs.flutterflow.io/concepts/file-handling/uploading-files) and the SDK say nothing about hidden details. So treat every upload as if they are still inside.

- **A smaller size or lower quality is not a cleaning step.** The app that we exported uses the package [`image_picker`](https://pub.dev/packages/image_picker). On Android, it copies the details, including the place, into the smaller photo.
- **The phone may hide the place, but do not count on it.** Android can hide it from apps that have no permission for it ([docs](https://developer.android.com/training/data-storage/shared/media#media-location-permission)). The time and the phone model are separate details.

## Check it with one photo

1. Take a photo with the location switched on for the camera. Do this in a public place, not at home.
2. Copy the original file to a computer. Do not send it through a chat app, because that can change the file.
3. Look at the details. On a Mac, open the photo in Preview and choose **Tools > Show Location Info**. If it is grey, there is no place in the file ([Apple's guide](https://support.apple.com/guide/preview/prvw19865/mac)). On any computer, the free [ExifTool](https://exiftool.org/) shows much more: `exiftool -a -G1 photo.jpg` lists every detail in the file.
4. The original must show a place. If it does not, the test proves nothing, so take another photo.
5. Upload the same photo with your app, download the file from storage, and look again. Do this on iPhone, Android and the web, because each can behave differently.

## Make a clean copy before the upload

The action below reads the picture, keeps only its pixels, and writes a new PNG file. The page keeps the clean copy in the page state `cleanedPhoto`.

```dart
final isChosen = app.customFunction(
  'isChosen',
  args: {'photo': uploadedFile},
  returns: bool_,
  description: 'Says whether there really is a photo.',
  code: 'return photo?.bytes?.isNotEmpty ?? false;',
);

final dynamic cleanPhoto = app.customAction(
  'cleanPhoto',
  args: {'photo': uploadedFile},
  returns: uploadedFile,
  description: 'Makes a new PNG without hidden details. Empty when it fails.',
  code: r"""
import 'dart:typed_data';
import 'dart:ui' as ui;

Future<FFUploadedFile> cleanPhoto(FFUploadedFile? photo) async {
  const longestSide = 1600;
  const maxPixels = 50 * 1000 * 1000;
  final failed = FFUploadedFile(name: '', bytes: Uint8List(0));
  final original = photo?.bytes;
  if (original == null || original.isEmpty) return failed;
  ui.Codec? codec;
  ui.Image? image;
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(original);
    codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (width, height) {
        if (width * height > maxPixels) throw StateError('Too large');
        return width >= height
            ? ui.TargetImageSize(width: width > longestSide ? longestSide : null)
            : ui.TargetImageSize(height: height > longestSide ? longestSide : null);
      },
    );
    if (codec.frameCount != 1) return failed; // an animated picture
    image = (await codec.getNextFrame()).image;
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    if (png == null) return failed;
    return FFUploadedFile(
      name: 'photo.png',
      bytes: png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
    );
  } catch (_) {
    return failed; // never the original
  } finally {
    image?.dispose();
    codec?.dispose();
  }
}
""",
);

app.ensurePage(
  'ItemPhotoPage',
  route: '/item-photo',
  state: {
    'cleanedPhoto': uploadedFile,
    'isReady': bool_.withDefault(false),
    'message': string.withDefault('No photo yet'),
  },
  body: Scaffold(
    body: Column(
      padding: 16,
      spacing: 12,
      crossAxis: CrossAxis.start,
      children: [
        Button(
          'Choose a photo',
          name: 'ChooseItemPhotoButton',
          width: double.infinity,
          height: 48,
          onTap: [
            const ClearUploadedData('pickItemPhoto'),
            SetState('isReady', false),
            SetState('message', 'No photo yet'),
            const UploadData(
              key: 'pickItemPhoto',
              actionName: 'pickItemPhoto',
              source: UploadSource.gallery,
              destination: UploadDestination.localFile,
            ),
            If(
              CustomFunction(
                isChosen,
                args: {'photo': const ActionResult.uploadedFile('pickItemPhoto')},
              ),
              then: [
                SetState('message', 'Preparing the photo...'),
                CallCustomAction(
                  cleanPhoto,
                  args: {'photo': const ActionResult.uploadedFile('pickItemPhoto')},
                  outputAs: 'cleanResult',
                ),
                SetState('cleanedPhoto', const ActionOutput('cleanResult')),
                If(
                  CustomFunction(isChosen, args: {'photo': State('cleanedPhoto')}),
                  then: [SetState('isReady', true), SetState('message', 'Ready')],
                  orElse: [SetState('message', 'Please choose another photo.')],
                ),
              ],
            ),
          ],
        ),
        Text(State('message'), name: 'PhotoMessage'),
        Button(
          'Upload photo',
          name: 'UploadItemPhotoButton',
          width: double.infinity,
          height: 48,
          visible: State('isReady'),
        ),
      ],
    ),
  ),
);
```

The first three actions forget the photo from before. Without them, somebody who cancels, or picks a file that is refused, would still see "Ready" and could upload the old photo. `isChosen` is the same function as on the photos page. FlutterFlow shows its own message **Success!** after the choice. It only means that the photo was chosen. Nothing was uploaded yet.

 Now add the upload in the editor. The script's `UploadData` can only send a photo that the user picks in that step, not one from the page state.

1. Select `UploadItemPhotoButton` and add the action **Upload/Save Media**.
2. Set **Upload Type** to Firebase or Supabase, and **File Type** to **Uploaded File**.
3. As the file, choose the page state **`cleanedPhoto`**. **Do not choose Widget State > Uploaded Local File.** That is the original, with all its details.
4. Save the address of the uploaded file as in [Save it in Firebase](photos-and-notifications.md#save-it-in-firebase).
5. Repeat the check above with the file from storage.

## Good to know

- **Size.** The longest side becomes at most 1600 pixels. Smaller photos keep their size. Change `longestSide` if you need another limit.
- **Format.** Flutter's own code can write PNG, but not JPEG. A photo as PNG often becomes much bigger than as JPEG, and that costs storage and data. Try 1200 pixels, or use a package that writes JPEG, such as [`flutter_image_compress`](https://pub.dev/packages/flutter_image_compress). It leaves EXIF out unless you set `keepExif: true`.
- **Orientation.** Many phones save a photo sideways, with a hidden note that says how to turn it. Flutter turns the picture while it reads it, so the copy should stand upright without the note. Test an upright and a sideways photo.
- **Animated pictures.** The action would keep only the first frame of an animated GIF, so it refuses it.
- **Large photos and memory.** An open picture needs about 4 bytes for each pixel. So 12 million pixels can need 48 MB, even if the file has only 3 MB. `maxPixels` is our own limit. If the memory runs out, the app can close, and `catch` cannot stop that. Clean one photo at a time and test on an old phone.
- **Other formats.** In a browser, FlutterFlow's photo picker accepted only PNG, JPEG, GIF and MP4 in our test app. It refuses other files, such as HEIC or WebP, with `Invalid file format`, before the action runs. On an iPhone, the picker normally hands over HEIC photos as JPEG. We did not test that.
- **The file name.** The copy is called `photo.png`, because the old name can contain a date or a person's name.

## When it fails

The action gives back an empty file. The page then asks for another photo and hides the upload button. **Never upload the original instead without telling the user.** They would think that it is clean. If you change the action, make sure that it never returns `photo`.

## What this does not do

It does not change what people can see. Faces, street signs, house numbers, car plates and documents stay in the picture, so tell users to look before they share. It also does not make the file private. For that you need [storage rules](photos-and-notifications.md#save-it-in-firebase). Photos that were uploaded earlier stay as they are.

## On the phone or on a server?

| | On the phone (this page) | On a server |
|---|---|---|
| The original leaves the phone | No | Yes, the server gets it first |
| Works for every upload | No, a changed app can skip it | Yes, if every upload must go through it |
| Cost | No server | Firebase needs the Blaze plan for [Cloud Functions](cloud-functions.md) |

For a small app, start on the phone. Use a server when you must be sure about every file. Then upload to a private folder, make the clean copy there, show only that copy, and delete the original. The common tool `sharp` [removes hidden details by default](https://sharp.pixelplumbing.com/api-output/), also the note about the orientation, so turn the picture upright first.
