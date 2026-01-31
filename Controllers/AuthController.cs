using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.IdentityModel.Tokens;
using System.IdentityModel.Tokens.Jwt;
using System.Security.Claims;
using System.Security.Cryptography;
using System.Text;
using StoreAPI.Services;

namespace StoreAPI.Controllers;

[ApiController]
[Route("api/[controller]")]
public class AuthController : ControllerBase
{
    private readonly DatabaseSettingsService _dbSettings;
    private readonly string _jwtKey;

    public AuthController(DatabaseSettingsService dbSettings, IConfiguration config)
    {
        _dbSettings = dbSettings;
        _jwtKey = config["Jwt:Key"] ?? "YourSuperSecretKeyHere123456789!@#";
    }

    [HttpPost("login")]
    public async Task<IActionResult> Login([FromBody] LoginRequest request)
    {
        try
        {
            // التحقق من البيانات المدخلة
            if (string.IsNullOrWhiteSpace(request.Username) || string.IsNullOrWhiteSpace(request.Password))
            {
                return Ok(new { success = false, message = "يرجى إدخال اسم المستخدم وكلمة المرور" });
            }

            var hashedPassword = HashPassword(request.Password);
            
            string connectionString;
            try
            {
                connectionString = _dbSettings.GetConnectionString();
            }
            catch (Exception ex)
            {
                return Ok(new { success = false, message = $"خطأ في إعدادات قاعدة البيانات: {ex.Message}" });
            }

            using var conn = new SqlConnection(connectionString);
            
            try
            {
                await conn.OpenAsync();
            }
            catch (Exception ex)
            {
                return Ok(new { success = false, message = $"فشل الاتصال بقاعدة البيانات: {ex.Message}" });
            }

            var sql = @"SELECT UserID, UserName, EmployeeName, Role, Access_Items 
                       FROM Users1 WHERE UserName = @User AND Password = @Pass";

            using var cmd = new SqlCommand(sql, conn);
            cmd.Parameters.AddWithValue("@User", request.Username);
            cmd.Parameters.AddWithValue("@Pass", hashedPassword);

            using var reader = await cmd.ExecuteReaderAsync();

            if (await reader.ReadAsync())
            {
                var token = GenerateToken(
                    reader["UserName"]?.ToString() ?? "", 
                    reader["Role"]?.ToString() ?? "User"
                );

                return Ok(new
                {
                    success = true,
                    message = "تم تسجيل الدخول بنجاح",
                    data = new
                    {
                        token,
                        username = reader["UserName"]?.ToString(),
                        employeeName = reader["EmployeeName"]?.ToString() ?? reader["UserName"]?.ToString(),
                        role = reader["Role"]?.ToString() ?? "User",
                        permissions = reader["Access_Items"]?.ToString()?.Split(',', StringSplitOptions.RemoveEmptyEntries) ?? Array.Empty<string>()
                    }
                });
            }

            return Ok(new { success = false, message = "اسم المستخدم أو كلمة المرور غير صحيحة" });
        }
        catch (Exception ex)
        {
            Console.WriteLine($"❌ Login Error: {ex}");
            return Ok(new { success = false, message = $"خطأ: {ex.Message}" });
        }
    }

    private string GenerateToken(string username, string role)
    {
        var tokenHandler = new JwtSecurityTokenHandler();
        var key = Encoding.ASCII.GetBytes(_jwtKey);
        var tokenDescriptor = new SecurityTokenDescriptor
        {
            Subject = new ClaimsIdentity(new[]
            {
                new Claim(ClaimTypes.Name, username),
                new Claim(ClaimTypes.Role, role)
            }),
            Expires = DateTime.UtcNow.AddDays(30),
            SigningCredentials = new SigningCredentials(
                new SymmetricSecurityKey(key),
                SecurityAlgorithms.HmacSha256Signature)
        };
        var token = tokenHandler.CreateToken(tokenDescriptor);
        return tokenHandler.WriteToken(token);
    }

    private string HashPassword(string password)
    {
        using var sha = SHA256.Create();
        var bytes = Encoding.UTF8.GetBytes(password);
        var hash = sha.ComputeHash(bytes);
        return BitConverter.ToString(hash).Replace("-", "");
    }
}

public class LoginRequest
{
    public string Username { get; set; } = "";
    public string Password { get; set; } = "";
}