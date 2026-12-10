# NT548 – Bài thực hành 01: Triển khai hạ tầng AWS bằng Terraform và CloudFormation

Triển khai cùng một hạ tầng mạng trên AWS bằng **Terraform** và **CloudFormation**. Mỗi dịch vụ là một module (Terraform) hoặc một nested stack (CloudFormation), có test case kiểm tra từng dịch vụ.

## Kiến trúc

- **VPC** `10.0.0.0/16`, một Availability Zone (`us-east-1a`)
- **Public subnet** `10.0.1.0/24`: ra Internet qua Internet Gateway, tự gán IP public
- **Private subnet** `10.0.2.0/24`: ra Internet qua NAT Gateway, không có IP public, Internet không kết nối vào được
- **Route Tables**: public `0.0.0.0/0 → IGW`, private `0.0.0.0/0 → NAT Gateway`
- **NAT Gateway** + Elastic IP đặt trong public subnet
- **EC2 bastion** (public subnet): chỉ nhận SSH cổng 22 từ IP của người quản trị
- **EC2 private** (private subnet): chỉ nhận SSH từ Security Group của bastion
- **Default Security Group** của VPC: gỡ toàn bộ rule inbound và outbound
- Cả hai máy EC2: Amazon Linux 2023, bắt buộc IMDSv2, ổ đĩa mã hoá

## Cấu trúc thư mục

```text
nt548-lab01/
├── terraform/
│   ├── main.tf, variables.tf, outputs.tf, providers.tf, versions.tf
│   ├── terraform.tfvars.example
│   ├── modules/
│   │   ├── vpc/              VPC, 2 subnet, IGW, Default SG
│   │   ├── nat_gateway/      Elastic IP + NAT Gateway
│   │   ├── route_tables/     public RT, private RT, gắn subnet
│   │   ├── security_groups/  SG bastion, SG private
│   │   └── ec2/              bastion + máy private
│   └── tests/                4 file *.tftest.hcl (11 run)
├── cloudformation/
│   ├── main.yaml             stack gốc gọi 5 nested stack
│   ├── modules/              vpc, nat-gateway, route-tables, security-groups, ec2
│   └── tests/kiem_tra_cfn.ps1   kiểm tra TC01–TC13 trên stack thật
└── scripts/
    ├── cfn_trien_khai.ps1    đóng gói + triển khai CloudFormation
    └── cfn_xoa.ps1           xoá stack CloudFormation
```

## Môi trường

| Thành phần | Phiên bản / giá trị |
| --- | --- |
| Tài khoản AWS | AWS Academy Learner Lab |
| Region | `us-east-1` |
| Key pair | `vockey` (file `labsuser.pem` tải từ **AWS Details → Download PEM**, đặt tại `~/.ssh/labsuser.pem`) |
| Terraform | ≥ 1.10 (đã thử với 1.17.3, AWS provider 6.75.0) |
| AWS CLI | v2 |
| Hệ điều hành | Windows 11, PowerShell 5.1, OpenSSH có sẵn của Windows |

Khoá AWS của Learner Lab đổi sau mỗi lần **Start Lab**. Trước khi chạy, copy khối *AWS CLI* trong **AWS Details** vào `~/.aws/credentials`, rồi kiểm tra:

```powershell
aws sts get-caller-identity
```

## Terraform

### Chạy

```powershell
cd terraform
$ip = (curl.exe -s https://checkip.amazonaws.com).Trim()
"my_ip_cidr = `"$ip/32`"" | Set-Content terraform.tfvars -Encoding ascii
terraform init
terraform validate
terraform apply
```

### Kiểm thử

Test tự động (tự tạo tài nguyên, kiểm tra rồi tự xoá, khoảng 8 phút):

```powershell
terraform test
```

Kết quả mong đợi: `Success! 11 passed, 0 failed.`

Kiểm tra kết nối thật sau khi `apply`:

```powershell
terraform output -raw ssh_config | Set-Content $HOME\.ssh\nt548_config -Encoding ascii
ssh -F $HOME\.ssh\nt548_config nt548-bastion "hostname"
ssh -F $HOME\.ssh\nt548_config nt548-private "curl -s https://checkip.amazonaws.com"
terraform output nat_public_ip
```

Lệnh `ssh` thứ hai phải in ra đúng `nat_public_ip`.

### Dọn tài nguyên

```powershell
terraform destroy
```

## CloudFormation

### Chạy

Script tự tạo S3 bucket chứa template con, tự lấy IP hiện tại, đóng gói (`aws cloudformation package`) và triển khai stack `nt548-lab01-cfn`:

```powershell
powershell -ExecutionPolicy Bypass -File scripts\cfn_trien_khai.ps1
```

Nếu tài khoản không cho Lambda dùng `LabRole` (bước khoá Default SG bị lỗi), chạy lại với `-KhoaDefaultSg false`.

### Kiểm thử

Kiểm tra lint:

```powershell
pip install cfn-lint
cfn-lint cloudformation/main.yaml cloudformation/modules/*.yaml
```

Kiểm tra 13 test case trên stack thật:

```powershell
powershell -ExecutionPolicy Bypass -File cloudformation\tests\kiem_tra_cfn.ps1
```

Kết quả mong đợi: `Ket qua: 13 dat, 0 truot`.

### Dọn tài nguyên

```powershell
powershell -ExecutionPolicy Bypass -File scripts\cfn_xoa.ps1
```

## Test case

| ID | Dịch vụ | Kiểm tra | Terraform | CloudFormation |
| --- | --- | --- | --- | --- |
| TC01 | VPC | CIDR `10.0.0.0/16`, bật DNS hostnames | `vpc.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC02 | Public subnet | Tự gán IP public | `vpc.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC03 | Private subnet | Không tự gán IP public | `vpc.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC04 | Internet Gateway | Gắn vào VPC | `vpc.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC05 | NAT Gateway | Nằm trong public subnet, có Elastic IP | `nat_va_route.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC06 | Route Tables | Public → IGW, private → NAT, gắn đúng subnet | `nat_va_route.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC07 | Default SG | Không còn rule inbound/outbound | `vpc.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC08 | SG public | Chỉ 1 rule: SSH 22 từ IP/32; chặn `0.0.0.0/0` | `security_groups.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC09 | SG private | SSH 22 chỉ từ SG public | `security_groups.tftest.hcl` | `kiem_tra_cfn.ps1` |
| TC10 | EC2 bastion | Có IP public, SSH vào được | `ec2.tftest.hcl` + `ssh` | `kiem_tra_cfn.ps1` |
| TC11 | EC2 private | Không có IP public, vào được qua bastion | `ec2.tftest.hcl` + `ssh` | `kiem_tra_cfn.ps1` |
| TC12 | NAT (end-to-end) | Máy private ra Internet bằng IP của NAT | `ssh` + `curl` | `kiem_tra_cfn.ps1` |
| TC13 | Kiểm tra âm | SSH thẳng vào máy private bị timeout | `ssh` | `kiem_tra_cfn.ps1` |

## Khác biệt giữa hai bản

- **Default Security Group:** Terraform dùng `aws_default_security_group` không có rule. CloudFormation không quản lý được SG mặc định, nên dùng một custom resource (Lambda chạy bằng `LabRole`) để gỡ rule.
- **SSH từ bastion sang máy private:** Terraform cho bastion đi ra theo Security Group của máy private. CloudFormation cho đi ra theo dải `10.0.2.0/24`, để tránh hai SG tham chiếu vòng nhau.
- **AMI:** Terraform tìm AMI Amazon Linux 2023 mới nhất bằng `data "aws_ami"`. CloudFormation đọc từ SSM Parameter Store.

NAT Gateway tính tiền theo giờ, nên xoá hạ tầng ngay sau khi kiểm thử xong.
