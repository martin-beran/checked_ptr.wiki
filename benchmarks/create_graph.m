function create_graph(name)
  val=eval(name);
  threads=reshape(val(:,1),6,8);
  writes=reshape(1./val(:,3),6,8);
  tpwt=reshape(mean(val(:,4:8),2)./val(:,2), 6,8);
  tpwa=tpwt./threads;
  
  tname=strrep(name, '_', '\_');
  
  figure(1);
  surf(log2(threads),log10(writes), tpwt*1e9);
  xlabel('log_2(threads)');
  ylabel('log_{10}(writes/reads)');
  zlabel('ns/op');
  title([tname, '\_threadops']);
  print([name, '_threadops.png'], '-dpng');
 
  figure(2);
  surf(log2(threads),log10(writes), tpwa*1e9);
  xlabel('log_2(threads)');
  ylabel('log_{10}(writes/reads)');
  zlabel('ns/op');
  title([tname, '\_allops']);
  print([name, '_allops.png'], '-dpng');
endfunction
