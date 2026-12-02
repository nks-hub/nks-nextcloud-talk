#include "clipboard_image.h"

#include <gtk/gtk.h>

#include <memory>

namespace {

constexpr gint64 kMaxBytes = 25 * 1024 * 1024;
constexpr char kSequence[] = "clipboard-image-sequence";

struct Request {
  FlMethodChannel* channel;
  FlMethodCall* call;
  guint sequence;
  gint64 limit;

  ~Request() {
    g_object_unref(channel);
    g_object_unref(call);
  }
};

guint Sequence(FlMethodChannel* channel) {
  return GPOINTER_TO_UINT(g_object_get_data(G_OBJECT(channel), kSequence));
}

void OwnerChanged(GtkClipboard*, GdkEventOwnerChange*, FlMethodChannel* channel) {
  g_object_set_data(G_OBJECT(channel), kSequence,
                    GUINT_TO_POINTER(Sequence(channel) + 1));
  fl_method_channel_invoke_method(channel, "changed", nullptr, nullptr, nullptr,
                                  nullptr);
}

GdkAtom ImageTarget(GdkAtom* targets, gint count) {
  // Read an encoded representation without decoding a full bitmap on the GTK
  // main thread. A text selection can also advertise an image rendering.
  if (!targets || gtk_targets_include_text(targets, count)) return GDK_NONE;
  const gchar* formats[] = {"image/png", "image/jpeg", "image/webp",
                            "image/gif", "image/bmp"};
  for (const auto* format : formats) {
    const GdkAtom atom = gdk_atom_intern_static_string(format);
    for (gint i = 0; i < count; ++i) {
      if (targets[i] == atom) return atom;
    }
  }
  return GDK_NONE;
}

void ContentsReceived(GtkClipboard*, GtkSelectionData* data, gpointer user_data) {
  std::unique_ptr<Request> request(static_cast<Request*>(user_data));
  gint length = 0;
  const guchar* bytes = gtk_selection_data_get_data_with_length(data, &length);
  g_autoptr(FlValue) result = nullptr;
  if (Sequence(request->channel) == request->sequence && bytes && length > 0 &&
      length <= request->limit) {
    result = fl_value_new_uint8_list(bytes, length);
  }
  fl_method_call_respond_success(request->call, result, nullptr);
}

void TargetsReceived(GtkClipboard* clipboard, GdkAtom* targets, gint count,
                     gpointer user_data) {
  std::unique_ptr<Request> request(static_cast<Request*>(user_data));
  GdkAtom target = ImageTarget(targets, count);
  if (Sequence(request->channel) != request->sequence || target == GDK_NONE) {
    fl_method_call_respond_success(request->call, nullptr, nullptr);
  } else if (request->limit == 0) {
    g_autofree gchar* id = g_strdup_printf("linux-%u", request->sequence);
    g_autoptr(FlValue) value = fl_value_new_string(id);
    fl_method_call_respond_success(request->call, value, nullptr);
  } else {
    gtk_clipboard_request_contents(clipboard, target, ContentsReceived,
                                   request.release());
  }
}

void ProvidePng(GtkClipboard*, GtkSelectionData* selection, guint,
                gpointer user_data) {
  auto* bytes = static_cast<FlValue*>(user_data);
  gtk_selection_data_set(selection, gdk_atom_intern_static_string("image/png"),
                         8, fl_value_get_uint8_list(bytes),
                         static_cast<gint>(fl_value_get_length(bytes)));
}

void ReleasePng(GtkClipboard*, gpointer user_data) {
  fl_value_unref(static_cast<FlValue*>(user_data));
}

void MethodCall(FlMethodChannel* channel, FlMethodCall* call, gpointer user_data) {
  auto* clipboard = GTK_CLIPBOARD(user_data);
  const gchar* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  if (g_str_equal(method, "writePng")) {
    gboolean written = FALSE;
    if (args && fl_value_get_type(args) == FL_VALUE_TYPE_UINT8_LIST &&
        fl_value_get_length(args) > 0 && fl_value_get_length(args) <= kMaxBytes) {
      gchar mime[] = "image/png";
      GtkTargetEntry target = {mime, 0, 0};
      FlValue* retained = fl_value_ref(args);
      written = gtk_clipboard_set_with_data(clipboard, &target, 1, ProvidePng,
                                            ReleasePng, retained);
      if (written) {
        gtk_clipboard_set_can_store(clipboard, &target, 1);
      } else {
        fl_value_unref(retained);
      }
    }
    g_autoptr(FlValue) value = fl_value_new_bool(written);
    fl_method_call_respond_success(call, value, nullptr);
    return;
  }
  gint64 limit = 0;
  if (g_str_equal(method, "read")) {
    if (!args || fl_value_get_type(args) != FL_VALUE_TYPE_INT ||
        fl_value_get_int(args) <= 0) {
      fl_method_call_respond_error(call, "invalid_arguments",
                                   "Expected a byte limit.", nullptr, nullptr);
      return;
    }
    limit = MIN(kMaxBytes, fl_value_get_int(args));
  } else if (!g_str_equal(method, "peek")) {
    fl_method_call_respond_not_implemented(call, nullptr);
    return;
  }
  auto* request = new Request{FL_METHOD_CHANNEL(g_object_ref(channel)),
                              FL_METHOD_CALL(g_object_ref(call)),
                              Sequence(channel), limit};
  gtk_clipboard_request_targets(clipboard, TargetsReceived, request);
}

}  // namespace

FlMethodChannel* clipboard_image_channel_new(FlBinaryMessenger* messenger) {
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  auto* channel = fl_method_channel_new(
      messenger, "com.nkshub.nextcloudtalk/clipboard_image",
      FL_METHOD_CODEC(codec));
  GtkClipboard* clipboard = gtk_clipboard_get(GDK_SELECTION_CLIPBOARD);
  g_signal_connect_object(clipboard, "owner-change", G_CALLBACK(OwnerChanged),
                          channel, static_cast<GConnectFlags>(0));
  fl_method_channel_set_method_call_handler(channel, MethodCall, clipboard, nullptr);
  return channel;
}
