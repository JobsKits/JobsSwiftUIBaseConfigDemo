//
//  JobsBridge.cs
//  JobsSwiftUIBaseConfigDemo
//
//  Created by Jobs on 2026年12月31日，星期四.
//

using System.Runtime.InteropServices;
using UnityEngine;
using UnityEngine.Scripting;

[DisallowMultipleComponent]
public sealed class JobsBridge : MonoBehaviour
{
#if UNITY_IOS && !UNITY_EDITOR
    [DllImport("__Internal")]
    private static extern void JobsUnityBridgeReady();

    [DllImport("__Internal")]
    private static extern void JobsUnityBridgeReply(
        [MarshalAs(UnmanagedType.LPUTF8Str)] string text
    );
#endif

    private void Start()
    {
#if UNITY_IOS && !UNITY_EDITOR
        JobsUnityBridgeReady();
#endif
    }

    // UnitySendMessage 通过字符串找方法，保留 IL2CPP 调用入口。
    [Preserve]
    public void ReceiveFromSwiftUI(string message)
    {
        string reply = "Unity → " + message;
#if UNITY_IOS && !UNITY_EDITOR
        JobsUnityBridgeReply(reply);
#else
        Debug.Log(reply);
#endif
    }
}
