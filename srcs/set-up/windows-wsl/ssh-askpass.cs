using System;
using System.IO;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;

internal static class WslDeployAskPass
{
    private static int Main(string[] args)
    {
        byte[] plain = null;
        try
        {
            // 지정한 playdata 계정의 비밀번호 질문에만 응답한다. 호스트 키 승인 질문은 거부한다.
            string host = Environment.GetEnvironmentVariable("WSL_DEPLOY_HOST") ?? "";
            if (!Regex.IsMatch(host, @"^192\.168\.0\.([1-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-4])$")) return 1;
            string prompt = String.Join(" ", args);
            string expected = "playdata@" + host + "'s password:";
            if (!String.Equals(prompt.Trim(), expected, StringComparison.OrdinalIgnoreCase)) return 1;
            string directory = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "WslDeploy");
            byte[] cipher = File.ReadAllBytes(Path.Combine(directory, "playdata.dpapi"));
            byte[] context = Encoding.UTF8.GetBytes("WslDeploy/playdata/v1");
            plain = ProtectedData.Unprotect(cipher, context, DataProtectionScope.CurrentUser);
            // 복호화한 값은 SSH의 비공개 파이프로만 전달하며 파일/명령 인수에 남기지 않는다.
            using (Stream output = Console.OpenStandardOutput())
            {
                output.Write(plain, 0, plain.Length);
                output.WriteByte(10);
            }
            return 0;
        }
        catch { return 1; }
        finally { if (plain != null) Array.Clear(plain, 0, plain.Length); }
    }
}
