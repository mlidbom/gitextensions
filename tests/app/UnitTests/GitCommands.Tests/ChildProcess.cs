using System.ComponentModel;
using System.Diagnostics;
using System.Runtime.InteropServices;
using System.Text;

namespace GitCommandsTests;

/// <summary>
///  Starts processes as children of another process.
/// </summary>
internal static class ChildProcess
{
    public static Process Start(Process parent, string commandLine, bool suspended)
    {
        nint size = 0;
        NativeMethods.InitializeProcThreadAttributeList(IntPtr.Zero, attributeCount: 1, flags: 0, ref size);
        IntPtr attributeList = Marshal.AllocHGlobal(size);
        IntPtr parentHandle = Marshal.AllocHGlobal(IntPtr.Size);
        try
        {
            ThrowIfFailed(NativeMethods.InitializeProcThreadAttributeList(attributeList, attributeCount: 1, flags: 0, ref size));
            Marshal.WriteIntPtr(parentHandle, parent.Handle);
            ThrowIfFailed(NativeMethods.UpdateProcThreadAttribute(attributeList, flags: 0, NativeMethods.PROC_THREAD_ATTRIBUTE_PARENT_PROCESS, parentHandle, IntPtr.Size, IntPtr.Zero, IntPtr.Zero));

            NativeMethods.StartupInfoEx startupInfo = new() { Size = Marshal.SizeOf<NativeMethods.StartupInfoEx>(), AttributeList = attributeList };
            uint creationFlags = NativeMethods.EXTENDED_STARTUPINFO_PRESENT | NativeMethods.CREATE_NO_WINDOW | (suspended ? NativeMethods.CREATE_SUSPENDED : 0);
            ThrowIfFailed(NativeMethods.CreateProcess(applicationName: null, new StringBuilder(commandLine), IntPtr.Zero, IntPtr.Zero, inheritHandles: false, creationFlags, IntPtr.Zero, currentDirectory: null, ref startupInfo, out NativeMethods.ProcessInformation processInformation));

            try
            {
                Process process = Process.GetProcessById(processInformation.ProcessId);

                // Let the process object open its own handle before the id can be reused.
                _ = process.SafeHandle;

                return process;
            }
            finally
            {
                NativeMethods.CloseHandle(processInformation.Thread);
                NativeMethods.CloseHandle(processInformation.Process);
            }
        }
        finally
        {
            Marshal.FreeHGlobal(parentHandle);
            Marshal.FreeHGlobal(attributeList);
        }

        static void ThrowIfFailed(bool succeeded)
        {
            if (!succeeded)
            {
                throw new Win32Exception();
            }
        }
    }

    private static class NativeMethods
    {
        public const uint CREATE_SUSPENDED = 0x00000004;
        public const uint EXTENDED_STARTUPINFO_PRESENT = 0x00080000;
        public const uint CREATE_NO_WINDOW = 0x08000000;
        public const nint PROC_THREAD_ATTRIBUTE_PARENT_PROCESS = 0x00020000;

        [StructLayout(LayoutKind.Sequential)]
        public struct ProcessInformation
        {
            public IntPtr Process;
            public IntPtr Thread;
            public int ProcessId;
            public int ThreadId;
        }

        [StructLayout(LayoutKind.Sequential)]
        public struct StartupInfoEx
        {
            public int Size;
            public IntPtr Reserved;
            public IntPtr Desktop;
            public IntPtr Title;
            public int X;
            public int Y;
            public int XSize;
            public int YSize;
            public int XCountChars;
            public int YCountChars;
            public int FillAttribute;
            public int Flags;
            public short ShowWindow;
            public short Reserved2Size;
            public IntPtr Reserved2;
            public IntPtr StandardInput;
            public IntPtr StandardOutput;
            public IntPtr StandardError;
            public IntPtr AttributeList;
        }

        [DllImport("kernel32.dll", SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        public static extern bool CloseHandle(IntPtr handle);

        [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        public static extern bool CreateProcess(string? applicationName, StringBuilder commandLine, IntPtr processAttributes, IntPtr threadAttributes, [MarshalAs(UnmanagedType.Bool)] bool inheritHandles, uint creationFlags, IntPtr environment, string? currentDirectory, ref StartupInfoEx startupInfo, out ProcessInformation processInformation);

        [DllImport("kernel32.dll", SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        public static extern bool InitializeProcThreadAttributeList(IntPtr attributeList, int attributeCount, int flags, ref nint size);

        [DllImport("kernel32.dll", SetLastError = true)]
        [return: MarshalAs(UnmanagedType.Bool)]
        public static extern bool UpdateProcThreadAttribute(IntPtr attributeList, uint flags, nint attribute, IntPtr value, nint size, IntPtr previousValue, IntPtr returnSize);
    }
}
