clear all
clc
n=14;%节点数;
b=20;%支路数;
ngnd=1;%对地支路数
tree=xlsread('IEEE14data1.xlsx');
node1=xlsread('IEEE14data2.xlsx');
node=node1;
gnd=[9 0 0.19];%对地支路（节点号 电导 电纳）
nitmax=1000;%最大迭代次数
err=1e-5;%最大允许误差

%基准取100MVA
nPQ=0;nPV=0;nBAN=0;

exch=zeros(1,n);
j=1;
for i=1:n
    if node1(i,2)==3
        nPQ=nPQ+1;
        node(j,:)=node(i,:);
        exch(i)=j;
        j=j+1;
    end
end
for i=1:n
    if node1(i,2)==2
        nPV=nPV+1;
        node(j,:)=node1(i,:);
        exch(i)=j;
        j=j+1;
    end
end
for i=1:n
    if node1(i,2)==1
        nBAN=i;
        exch(i)=j;
        node(n,:)=node1(i,:);
    end
end

for j=1:b
    for m=1:2
        tree(j,m)=exch(tree(j,m));
    end
end

for i=1:ngnd
    gnd(i,1)=exch(gnd(i,1));
end


YR=zeros(n,n);
YI=zeros(n,n);
Y=zeros(n,n);


for i=1:b
    if tree(i,6)==1
        mo=tree(i,3)^2+tree(i,4)^2;
        
        
        YR(tree(i,1),tree(i,1))=YR(tree(i,1),tree(i,1))+(tree(i,3)/mo)/tree(i,7)+(tree(i,3)/mo)*(1-tree(i,7))/tree(i,7)^2;
        YI(tree(i,1),tree(i,1))=YI(tree(i,1),tree(i,1))+(-tree(i,4)/mo)/tree(i,7)+(-tree(i,4)/mo)*(1-tree(i,7))/tree(i,7)^2;
        
        YR(tree(i,2),tree(i,2))=YR(tree(i,2),tree(i,2))+(tree(i,3)/mo)/tree(i,7)+(tree(i,3)/mo)*(tree(i,7)-1)/tree(i,7);
        YI(tree(i,2),tree(i,2))=YI(tree(i,2),tree(i,2))+(-tree(i,4)/mo)/tree(i,7)+(-tree(i,4)/mo)*(tree(i,7)-1)/tree(i,7);
        
        
        YR(tree(i,1),tree(i,2))=YR(tree(i,1),tree(i,2))-tree(i,3)/(tree(i,7)*mo);
        YI(tree(i,1),tree(i,2))=YI(tree(i,1),tree(i,2))+tree(i,4)/(tree(i,7)*mo);
        
        YR(tree(i,2),tree(i,1))=YR(tree(i,2),tree(i,1))-tree(i,3)/(tree(i,7)*mo);
        YI(tree(i,2),tree(i,1))=YI(tree(i,2),tree(i,1))+tree(i,4)/(tree(i,7)*mo);
    end
end


for cc=1:b
    if tree(cc,6)~=1
        i=tree(cc,1);
        j=tree(cc,2);
        mo=tree(cc,3)^2+tree(cc,4)^2;
        
        YR(i,i)=YR(i,i)+tree(cc,3)/mo;
        YI(i,i)=YI(i,i)-tree(cc,4)/mo+tree(cc,5);
        YR(j,j)=YR(j,j)+tree(cc,3)/mo;
        YI(j,j)=YI(j,j)-tree(cc,4)/mo+tree(cc,5);
        %互导纳
        YR(i,j)=YR(i,j)-tree(cc,3)/mo;
        YI(i,j)=YI(i,j)+tree(cc,4)/mo;
        YR(j,i)=YR(j,i)-tree(cc,3)/mo;
        YI(j,i)=YI(j,i)+tree(cc,4)/mo;
    end
end


for cc=1:ngnd
    i=gnd(cc,1);
    YR(i,i)=YR(i,i)+gnd(cc,2);
    YI(i,i)=YI(i,i)+gnd(cc,3);
end



snet=zeros(1,n);
for i=1:n
    snet(i)=node(i,3)+node(i,4)*1i-node(i,5)-node(i,6)*1i;
    
end


f=0;
nit=1;

tic
while(f==0&&nit<nitmax)
    
    str=zeros(1,n);
    for i=1:n
        psum=0;
        qsum=0;
        for j=1:n
            
            psum=psum+node(i,7)*node(j,7)*YR(i,j)*cos(node(i,8)-node(j,8))+node(i,7)*node(j,7)*YI(i,j)*sin(node(i,8)-node(j,8));
            
            qsum=qsum+node(i,7)*node(j,7)*YR(i,j)*sin(node(i,8)-node(j,8))-node(i,7)*node(j,7)*YI(i,j)*cos(node(i,8)-node(j,8));
            
        end
        str(i)=psum+qsum*1i;
    end
    
    P=zeros(1,n);
    Q=zeros(1,n);
    for i=1:n
        P(i)=real(str(i));
        Q(i)=imag(str(i)) ;
    end
    DS=snet-str;
    
    
    
    DP=zeros(1,n-1);
    DQ=zeros(1,nPQ);
    
    for i=1:n-1
        DP(i)=abs(real(DS(i)));
    end
    
    for i=1:nPQ
        DQ(i)=abs(imag(DS(i)));
    end
    A=max(DP);
    B=max(DQ);
    MAX=max(A,B);
    if MAX<err
        f=1;
    end
   
    
    DP=zeros(1,n-1);
    DQ=zeros(1,nPQ);
    
    for i=1:n-1
        DP(i)=real(DS(i));
    end
    
    for i=1:nPQ
        DQ(i)=imag(DS(i));
    end
    
    delt_PQ=[DP';DQ'];
    
    
    H=zeros(n-1,n-1);
    L=zeros(nPQ,nPQ);
    N=zeros(n-1,nPQ);
    K=zeros(nPQ,n-1);
   
    for i=1:n-1
        for j=1:n-1
            if i~=j
                H(i,j)=-node(i,7)*node(j,7)*(YR(i,j)*sin(node(i,8)-node(j,8))-YI(i,j)*cos(node(i,8)-node(j,8)));
            else
                H(i,j)=node(i,7)^2*YI(i,i)+Q(i);
            end
        end
    end
    
    for i=1:n-1
        for j=1:nPQ
            if i~=j
                N(i,j)=-node(i,7)*node(j,7)*(YR(i,j)*cos(node(i,8)-node(j,8))+YI(i,j)*sin(node(i,8)-node(j,8)));
            else
                N(i,j)=-node(i,7)^2*YR(i,i)-P(i);
            end
        end
    end
    
    for i=1:nPQ
        for j=1:n-1
            if i~=j
                K(i,j)=node(i,7)*node(j,7)*(YR(i,j)*cos(node(i,8)-node(j,8))+YI(i,j)*sin(node(i,8)-node(j,8)));
            else
                K(i,j)=node(i,7)^2*YR(i,i)-P(i);
            end
        end
    end
    
    for i=1:nPQ
        for j=1:nPQ
            if i~=j
                L(i,j)=-node(i,7)*node(j,7)*(YR(i,j)*sin(node(i,8)-node(j,8))-YI(i,j)*cos(node(i,8)-node(j,8)));
            else
                L(i,j)=node(i,7)^2*YI(i,i)-Q(i);
            end
        end
    end
    JX=[H N;K L];
    
    Ud2=zeros(nPQ,nPQ);
    for i=1:nPQ
        for j=1:nPQ
            if i==j
                Ud2(i,j)=node(i,7);
            end
        end
    end
    delt=-inv(JX)*delt_PQ;
    
    delt_p=delt(1:n-1,1);
    delt_a=Ud2*delt(n:n+nPQ-1,1);
    
    node(1:n-1,8)=node(1:n-1,8)+delt_p;
    node(1:nPQ,7)=node(1:nPQ,7)+delt_a;
    nit=nit+1;
end

toc


for i=1:n
    if node(i,2)==2
        node(i,4)=imag(str(i))+node(i,6);
    elseif node(i,2)==1
        node(i,3)=real(str(i))+node(i,5);
        node(i,4)=imag(str(i))+node(i,6);
    end
end

node=sortrows(node)
xlswrite('IEEE14result.xlsx',node,'A2:H15');