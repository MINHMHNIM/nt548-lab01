# NT548 – Bài thực hành 01: Triển khai hạ tầng AWS bằng Terraform và CloudFormation

Triển khai cùng một hạ tầng mạng trên AWS bằng **Terraform** và **CloudFormation**. Mỗi dịch vụ được viết thành một module riêng và có test case kiểm tra.

## Kiến trúc

- **VPC** `10.0.0.0/16`, một Availability Zone
- **Public subnet** `10.0.1.0/24`: ra Internet qua Internet Gateway
- **Private subnet** `10.0.2.0/24`: ra Internet qua NAT Gateway, Internet không kết nối vào được
- **Route Tables**: public → IGW, private → NAT Gateway
- **NAT Gateway** + Elastic IP đặt trong public subnet
- **EC2 public (bastion)**: chỉ nhận SSH (cổng 22) từ IP được chỉ định
- **EC2 private**: chỉ nhận SSH từ Security Group của bastion
- **Default Security Group** của VPC: gỡ toàn bộ rule

## Cấu trúc thư mục

```text
nt548-lab01/
├── terraform/
│   ├── modules/
│   │   ├── vpc/
│   │   ├── nat_gateway/
│   │   ├── route_tables/
│   │   ├── security_groups/
│   │   └── ec2/
│   └── tests/
├── cloudformation/
│   ├── modules/
│   ├── params/
│   └── tests/
└── scripts/
```

## Môi trường

| Thành phần | Phiên bản / giá trị |
| --- | --- |
| Tài khoản AWS | AWS Academy Learner Lab |
| Region | `us-east-1` |
| Key pair | `vockey` (file `labsuser.pem` tải từ AWS Details) |
| Terraform | ≥ 1.10 |
| AWS CLI | v2 |

Khoá AWS của Learner Lab đổi sau mỗi lần **Start Lab**: copy khối *AWS CLI* trong **AWS Details** vào `~/.aws/credentials` trước khi chạy.

## Cách chạy

_Đang cập nhật._

## Kiểm thử

_Đang cập nhật._

## Dọn tài nguyên

_Đang cập nhật._ NAT Gateway tính tiền theo giờ, nên xoá hạ tầng ngay sau khi kiểm thử xong.
