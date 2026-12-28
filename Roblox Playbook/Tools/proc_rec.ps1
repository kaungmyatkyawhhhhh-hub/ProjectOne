# Records ONE program's sound only (Windows process loopback), no install needed. .\proc_rec.ps1 out.wav seconds pid
param([string]$Out, [double]$Seconds, [int]$ProcId)
Add-Type -TypeDefinition @'
using System; using System.IO; using System.Runtime.InteropServices; using System.Diagnostics; using System.Threading;
[ComImport, Guid("72A22D78-CDE4-431D-B8CC-843A71199B6D"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IActivateOp { [PreserveSig] int GetActivateResult(out int hr, [MarshalAs(UnmanagedType.IUnknown)] out object o); }
[ComImport, Guid("41D949AB-9862-444A-80F6-C261334DA5EB"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IActivateDone { void ActivateCompleted(IActivateOp op); }
[ComImport, Guid("94EA2B94-E9CC-49E0-C0FF-EE64CA8F5B90"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
public interface IAgile {}
public class Done : IActivateDone, IAgile { public ManualResetEvent Set = new ManualResetEvent(false); public void ActivateCompleted(IActivateOp op) { Set.Set(); } }
[ComImport, Guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioClient {
  [PreserveSig] int Initialize(int share, int flags, long dur, long period, IntPtr fmt, IntPtr session);
  [PreserveSig] int GetBufferSize(out uint n); [PreserveSig] int GetStreamLatency(out long l); [PreserveSig] int GetCurrentPadding(out uint p);
  [PreserveSig] int IsFormatSupported(int share, IntPtr fmt, out IntPtr closest); [PreserveSig] int GetMixFormat(out IntPtr fmt);
  [PreserveSig] int GetDevicePeriod(out long a, out long b); [PreserveSig] int Start(); [PreserveSig] int Stop(); [PreserveSig] int Reset();
  [PreserveSig] int SetEventHandle(IntPtr h); [PreserveSig] int GetService(ref Guid iid, [MarshalAs(UnmanagedType.IUnknown)] out object o);
}
[ComImport, Guid("C8ADBD64-E71E-48a0-A4DE-185C395CD317"), InterfaceType(ComInterfaceType.InterfaceIsIUnknown)]
interface IAudioCaptureClient {
  [PreserveSig] int GetBuffer(out IntPtr data, out uint frames, out uint flags, out ulong devPos, out ulong qpc);
  [PreserveSig] int ReleaseBuffer(uint frames); [PreserveSig] int GetNextPacketSize(out uint frames);
}
public static class Loop {
  static void Check(int hr) { if (hr < 0) Marshal.ThrowExceptionForHR(hr); }
  [DllImport("Mmdevapi.dll", PreserveSig = false)]
  static extern void ActivateAudioInterfaceAsync([MarshalAs(UnmanagedType.LPWStr)] string path, [MarshalAs(UnmanagedType.LPStruct)] Guid iid, IntPtr prop, IActivateDone done, out IActivateOp op);
  public static string Record(string path, double seconds, int pid) {
    var pars = Marshal.AllocHGlobal(12); Marshal.WriteInt32(pars, 0, 1); Marshal.WriteInt32(pars, 4, pid); Marshal.WriteInt32(pars, 8, 0);
    var prop = Marshal.AllocHGlobal(24); for (int i = 0; i < 24; i++) Marshal.WriteByte(prop, i, 0);
    Marshal.WriteInt16(prop, 0, 65); Marshal.WriteInt32(prop, 8, 12); Marshal.WriteIntPtr(prop, 16, pars);
    var done = new Done(); IActivateOp op; ActivateAudioInterfaceAsync("VAD\\Process_Loopback", typeof(IAudioClient).GUID, prop, done, out op);
    done.Set.WaitOne(5000); int hr; object o; Check(op.GetActivateResult(out hr, out o)); Check(hr);
    var client = (IAudioClient)o; int ch = 2, rate = 48000;
    var fmt = Marshal.AllocHGlobal(18); Marshal.WriteInt16(fmt, 0, 3); Marshal.WriteInt16(fmt, 2, (short)ch); Marshal.WriteInt32(fmt, 4, rate);
    Marshal.WriteInt32(fmt, 8, rate * ch * 4); Marshal.WriteInt16(fmt, 12, (short)(ch * 4)); Marshal.WriteInt16(fmt, 14, 32); Marshal.WriteInt16(fmt, 16, 0);
    Check(client.Initialize(0, unchecked((int)0x80060000), 10000000, 0, fmt, IntPtr.Zero));
    var ev = new AutoResetEvent(false); Check(client.SetEventHandle(ev.SafeWaitHandle.DangerousGetHandle()));
    var iidCap = typeof(IAudioCaptureClient).GUID; Check(client.GetService(ref iidCap, out o)); var cap = (IAudioCaptureClient)o;
    long total = (long)(seconds * rate), written = 0; double peak = 0;
    using (var w = new BinaryWriter(File.Create(path))) {
      w.Write(new byte[44]); Check(client.Start()); var sw = Stopwatch.StartNew();
      while (written < total) {
        uint n; Check(cap.GetNextPacketSize(out n));
        while (n > 0) {
          IntPtr data; uint frames, flags; ulong a, b; Check(cap.GetBuffer(out data, out frames, out flags, out a, out b));
          var buf = new float[frames * ch]; if ((flags & 2) == 0) Marshal.Copy(data, buf, 0, buf.Length);
          foreach (var v in buf) { var c = Math.Max(-1f, Math.Min(1f, v)); peak = Math.Max(peak, Math.Abs(c)); w.Write((short)(c * 32767)); }
          written += frames; Check(cap.ReleaseBuffer(frames)); Check(cap.GetNextPacketSize(out n));
        }
        // nothing playing gives no packets: keep the clock with silence
        long due = (long)(sw.Elapsed.TotalSeconds * rate) - rate / 5;
        while (written < due && written < total) { for (int i = 0; i < ch; i++) w.Write((short)0); written++; }
        Thread.Sleep(5);
      }
      client.Stop(); long bytes = written * ch * 2; w.Seek(0, SeekOrigin.Begin);
      w.Write("RIFF".ToCharArray()); w.Write((int)(36 + bytes)); w.Write("WAVEfmt ".ToCharArray()); w.Write(16); w.Write((short)1); w.Write((short)ch);
      w.Write(rate); w.Write(rate * ch * 2); w.Write((short)(ch * 2)); w.Write((short)16); w.Write("data".ToCharArray()); w.Write((int)bytes);
    }
    return "rate " + rate + " ch " + ch + " frames " + written + " peak " + peak.ToString("0.000");
  }
}
'@
[Loop]::Record([System.IO.Path]::GetFullPath($Out), $Seconds, $ProcId)
