resource "aws_vpc" "pvpc1"{
    cidr_block = "10.0.0.0/16"
    tags = {
    Name = "tf-vpc"
  }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.pvpc1.id

}

resource "aws_subnet" "public_subnet_1" {
    vpc_id = aws_vpc.pvpc1.id
    cidr_block ="10.0.0.0/24"
    availability_zone = "us-east-1a"
    map_public_ip_on_launch = true
    tags = {
    Name = "public_subnet_1"
  }

  
}

resource "aws_subnet" "public_subnet_2" {
    vpc_id = aws_vpc.pvpc1.id
    cidr_block ="10.0.1.0/24"
    availability_zone = "us-east-1a"
    map_public_ip_on_launch = true
    tags = {
    Name = "public_subnet_2"
  }

  
}


resource "aws_subnet" "private_subnet_1" {
    vpc_id = aws_vpc.pvpc1.id
    cidr_block ="10.0.10.0/24"
    availability_zone = "us-east-1a"
     tags = {
    Name = "private_subnet_1"
  }
    
  
}

resource "aws_subnet" "private_subnet_2" {
    vpc_id = aws_vpc.pvpc1.id
    cidr_block ="10.0.20.0/24"
    availability_zone = "us-east-1a"
    tags = {
    Name = "private_subnet_2"
  }
   
  
}

resource "aws_route_table" "RT" {
    vpc_id = aws_vpc.pvpc1.id
    route {
        cidr_block = "0.0.0.0/0"
        gateway_id = aws_internet_gateway.igw.id
    }
  
}

resource "aws_route_table_association" "rt1" {
    subnet_id = aws_subnet.public_subnet_1.id
    route_table_id = aws_route_table.RT.id
  
}

resource "aws_route_table_association" "rt2" {
    subnet_id = aws_subnet.public_subnet_2.id
    route_table_id = aws_route_table.RT.id
  
}

resource "aws_eip" "nat_eip" {
    domain = "vpc"
  
}

resource "aws_nat_gateway" "ngw" {
    allocation_id = aws_eip.nat_eip.id
    subnet_id = aws_subnet.public_subnet_1.id
  
}

resource "aws_route_table" "private_rt" {
    vpc_id = aws_vpc.pvpc1.id
  
}

resource "aws_route" "aws_private_internet_access" {
    route_table_id = aws_route_table.private_rt.id
    destination_cidr_block = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.ngw.id
  
}

resource "aws_route_table_association" "private_rt1" {
    subnet_id = aws_subnet.private_subnet_1.id
    route_table_id = aws_route_table.private_rt.id
    
  
}

resource "aws_route_table_association" "private_rt2" {
    subnet_id = aws_subnet.private_subnet_2.id
    route_table_id = aws_route_table.private_rt.id
  
}

