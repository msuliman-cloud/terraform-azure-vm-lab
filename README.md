# Terraform Azure VM Lab

Azure environment deployed with Terraform.

## Resources
- Resource Group
- Network Security Group (RDP)
- Virtual Network with 2 subnets
- NSG associated with both subnets
- Network Interface
- Windows Server 2022 VM

## Usage
1. Replace the "......" values with your own (never commit real secrets).
2. Run:

    terraform init
    terraform plan
    terraform apply

3. Clean up:

    terraform destroy

## Note
RDP is open to any source for lab purposes only. Restrict it to your IP.